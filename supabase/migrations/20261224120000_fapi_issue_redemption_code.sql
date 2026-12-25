-- FAPI medal purchase → single-use Vandery redemption code.
-- Hash only. Plaintext is never stored.
-- Do NOT apply to production from the implementation PR. Prod apply is Ask first.
--
-- A FAPI order creates a proforma and a tax invoice with different ids and the
-- same invoice_group_id. The partial unique index makes issuance idempotent
-- on that group.
--
-- Seed rows are guarded by challenge existence so `psql -f` on a clean test
-- database without prod challenge rows does not fail the foreign key.

alter table public.challenge_redemption_codes
  add column if not exists fapi_invoice_group_id text,
  add column if not exists fapi_invoice_id text,
  add column if not exists fapi_form_id integer,
  add column if not exists se_synced_at timestamptz,
  add column if not exists se_sync_claimed_at timestamptz;

comment on column public.challenge_redemption_codes.fapi_invoice_group_id is
  'FAPI invoice_group_id shared by the proforma and the tax invoice of one order. Null for CSV-imported codes.';

comment on column public.challenge_redemption_codes.fapi_invoice_id is
  'FAPI invoice id that first issued this code. Later documents in the same group do not replace it.';

comment on column public.challenge_redemption_codes.fapi_form_id is
  'FAPI sales form id that mapped to this challenge at issuance.';

comment on column public.challenge_redemption_codes.se_synced_at is
  'Set after SmartEmailing import succeeds. Null means the code exists but the email has not been handed off yet.';

comment on column public.challenge_redemption_codes.se_sync_claimed_at is
  'Lease held while one webhook invocation imports the contact into SmartEmailing. A stale lease can be reclaimed after two minutes.';

create unique index if not exists challenge_redemption_codes_fapi_invoice_group_uidx
  on public.challenge_redemption_codes (fapi_invoice_group_id)
  where fapi_invoice_group_id is not null;

create table if not exists public.challenge_redemption_forms (
  fapi_form_id integer primary key,
  challenge_id uuid not null references public.challenges (id) on delete restrict,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

comment on table public.challenge_redemption_forms is
  'Maps a FAPI medal sales form on vyslapni.cz to the Vandery challenge whose redemption code is issued after payment.';

alter table public.challenge_redemption_forms enable row level security;

revoke all on table public.challenge_redemption_forms from public, anon, authenticated;
grant all on table public.challenge_redemption_forms to service_role;

drop policy if exists challenge_redemption_forms_deny_client
  on public.challenge_redemption_forms;
create policy challenge_redemption_forms_deny_client
  on public.challenge_redemption_forms
  for all
  to anon, authenticated
  using (false)
  with check (false);

insert into public.challenge_redemption_forms (fapi_form_id, challenge_id)
select v.fapi_form_id, v.challenge_id
from (
  values
    (188757, '7f5eaf37-9efb-47da-935f-ff9e986cc197'::uuid),
    (228996, 'f7d9a26d-cb6e-4391-934c-8b3ce9b6b293'::uuid),
    (315679, '3eb22c56-4785-40b7-8d48-34d06b1fc707'::uuid),
    (315673, '7cb91390-1509-49c7-a0b6-b3f63fcdf202'::uuid),
    (315682, '81ec84d0-d28d-4551-b92e-23fa5f7b47af'::uuid),
    (315667, '504286d2-913c-41a8-8738-b3540e3556c1'::uuid),
    (315688, '0f48698b-832f-432f-b40e-020a53085a87'::uuid)
) as v(fapi_form_id, challenge_id)
where exists (
  select 1 from public.challenges c where c.id = v.challenge_id
)
on conflict (fapi_form_id) do nothing;

-- Idempotent issue. Edge hashes the code and never stores plaintext.
-- A second call with the same invoice_group_id returns the existing row.
create or replace function public.issue_redemption_code_for_invoice(
  p_fapi_invoice_group_id text,
  p_fapi_invoice_id text,
  p_fapi_form_id integer,
  p_challenge_id uuid,
  p_buyer_email text,
  p_code_hash text,
  p_code_hint text,
  p_expires_at timestamptz,
  p_source text default 'fapi_medal',
  p_created_by text default 'fapi-issue-redemption-code'
) returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_group text;
  v_invoice text;
  v_email text;
  v_hash text;
  v_hint text;
  v_source text;
  v_created_by text;
  v_row public.challenge_redemption_codes%rowtype;
begin
  v_group := nullif(btrim(coalesce(p_fapi_invoice_group_id, '')), '');
  v_invoice := nullif(btrim(coalesce(p_fapi_invoice_id, '')), '');
  v_email := lower(btrim(coalesce(p_buyer_email, '')));
  v_hash := lower(btrim(coalesce(p_code_hash, '')));
  v_hint := nullif(btrim(coalesce(p_code_hint, '')), '');
  v_source := coalesce(nullif(btrim(coalesce(p_source, '')), ''), 'fapi_medal');
  v_created_by := coalesce(
    nullif(btrim(coalesce(p_created_by, '')), ''),
    'fapi-issue-redemption-code'
  );

  if v_group is null then
    raise exception 'invoice_group_id required' using errcode = '22023';
  end if;
  if v_invoice is null then
    raise exception 'invoice_id required' using errcode = '22023';
  end if;
  if p_challenge_id is null then
    raise exception 'challenge_id required' using errcode = '22023';
  end if;
  if v_email = '' then
    raise exception 'buyer_email required' using errcode = '22023';
  end if;
  if v_hash !~ '^[0-9a-f]{64}$' then
    raise exception 'code_hash invalid' using errcode = '22023';
  end if;

  select *
    into v_row
  from public.challenge_redemption_codes
  where fapi_invoice_group_id = v_group
  for update;

  if found then
    return jsonb_build_object(
      'created', false,
      'id', v_row.id,
      'code_hash', v_row.code_hash,
      'se_synced_at', v_row.se_synced_at
    );
  end if;

  begin
    insert into public.challenge_redemption_codes (
      challenge_id,
      code_hash,
      code_hint,
      buyer_email,
      expires_at,
      source,
      created_by,
      fapi_invoice_group_id,
      fapi_invoice_id,
      fapi_form_id
    ) values (
      p_challenge_id,
      v_hash,
      v_hint,
      v_email,
      p_expires_at,
      v_source,
      v_created_by,
      v_group,
      v_invoice,
      p_fapi_form_id
    )
    returning * into v_row;
  exception
    when unique_violation then
      select *
        into v_row
      from public.challenge_redemption_codes
      where fapi_invoice_group_id = v_group;
      if found then
        return jsonb_build_object(
          'created', false,
          'id', v_row.id,
          'code_hash', v_row.code_hash,
          'se_synced_at', v_row.se_synced_at
        );
      end if;
      -- (challenge_id, code_hash) collided with a different code. Edge retries
      -- with the next HMAC attempt. Do not leak the colliding hash.
      return jsonb_build_object('created', false, 'error', 'hash_collision');
  end;

  return jsonb_build_object(
    'created', true,
    'id', v_row.id,
    'code_hash', v_row.code_hash,
    'se_synced_at', v_row.se_synced_at
  );
end;
$$;

comment on function public.issue_redemption_code_for_invoice(
  text, text, integer, uuid, text, text, text, timestamptz, text, text
) is
  'Service-role issue of one hashed redemption code per FAPI invoice_group_id. Returns the existing row on replay. hash_collision asks the Edge function to try the next HMAC attempt.';

revoke all on function public.issue_redemption_code_for_invoice(
  text, text, integer, uuid, text, text, text, timestamptz, text, text
) from public, anon, authenticated;
grant execute on function public.issue_redemption_code_for_invoice(
  text, text, integer, uuid, text, text, text, timestamptz, text, text
) to service_role;

create or replace function public.mark_redemption_code_se_synced(
  p_id uuid
) returns timestamptz
language plpgsql
security definer
set search_path = public
as $$
declare
  v_synced timestamptz;
begin
  if p_id is null then
    raise exception 'id required' using errcode = '22023';
  end if;

  update public.challenge_redemption_codes
  set se_synced_at = coalesce(se_synced_at, now()),
      se_sync_claimed_at = null
  where id = p_id
  returning se_synced_at into v_synced;

  if not found then
    raise exception 'redemption code not found' using errcode = 'P0002';
  end if;

  return v_synced;
end;
$$;

comment on function public.mark_redemption_code_se_synced(uuid) is
  'Service-role stamp of se_synced_at after SmartEmailing import succeeds. Idempotent.';

revoke all on function public.mark_redemption_code_se_synced(uuid)
  from public, anon, authenticated;
grant execute on function public.mark_redemption_code_se_synced(uuid)
  to service_role;

-- One in-flight SmartEmailing import per code. A crashed worker's lease
-- expires after two minutes so a FAPI retry can import again.
create or replace function public.claim_redemption_code_se_sync(
  p_id uuid
) returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_synced timestamptz;
  v_claimed timestamptz;
begin
  if p_id is null then
    raise exception 'id required' using errcode = '22023';
  end if;

  update public.challenge_redemption_codes
  set se_sync_claimed_at = now()
  where id = p_id
    and se_synced_at is null
    and (
      se_sync_claimed_at is null
      or se_sync_claimed_at < now() - interval '2 minutes'
    )
  returning se_synced_at, se_sync_claimed_at
    into v_synced, v_claimed;

  if found then
    return jsonb_build_object('claimed', true, 'se_synced_at', v_synced);
  end if;

  select se_synced_at, se_sync_claimed_at
    into v_synced, v_claimed
  from public.challenge_redemption_codes
  where id = p_id;

  if not found then
    raise exception 'redemption code not found' using errcode = 'P0002';
  end if;

  return jsonb_build_object(
    'claimed', false,
    'se_synced_at', v_synced
  );
end;
$$;

comment on function public.claim_redemption_code_se_sync(uuid) is
  'Service-role lease for one SmartEmailing import. claimed=false means another invocation holds the lease or the row is already synced.';

revoke all on function public.claim_redemption_code_se_sync(uuid)
  from public, anon, authenticated;
grant execute on function public.claim_redemption_code_se_sync(uuid)
  to service_role;

create or replace function public.release_redemption_code_se_claim(
  p_id uuid
) returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_id is null then
    raise exception 'id required' using errcode = '22023';
  end if;

  update public.challenge_redemption_codes
  set se_sync_claimed_at = null
  where id = p_id
    and se_synced_at is null;
end;
$$;

comment on function public.release_redemption_code_se_claim(uuid) is
  'Service-role release of an unfinished SmartEmailing import lease so a FAPI retry can claim it immediately.';

revoke all on function public.release_redemption_code_se_claim(uuid)
  from public, anon, authenticated;
grant execute on function public.release_redemption_code_se_claim(uuid)
  to service_role;
