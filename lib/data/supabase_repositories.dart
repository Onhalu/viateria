import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../config/auth_redirect.dart';
import '../domain/challenge_photos.dart';
import '../domain/fapi_offer.dart';
import '../domain/photo_verify.dart';
import '../domain/redemption_code.dart';
import '../l10n/locale_controller.dart';
import '../models/models.dart';
import 'auth_identity.dart';
import 'challenge_mapping.dart';
import 'repositories.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client) {
    _authSubscription = _client.auth.onAuthStateChange.listen(
      (event) {
        // Set the flag before the profile emit so a router refresh in the
        // same turn still sees the recovery session.
        if (event.event == AuthChangeEvent.passwordRecovery) {
          _setPasswordRecovery(true);
        } else if (event.event == AuthChangeEvent.signedOut) {
          _setPasswordRecovery(false);
        }
        if (_profiles.isClosed) return;
        _profiles.add(_mapUser(event.session?.user));
      },
      onError: (Object error, StackTrace stack) {
        final failure = _failureFrom(error);
        if (failure != null && !_failures.isClosed) {
          _failures.add(failure);
        }
      },
    );
  }

  final SupabaseClient _client;
  final _profiles = StreamController<Profile?>.broadcast();
  final _failures = StreamController<Object>.broadcast();
  final _recovery = StreamController<bool>.broadcast();
  late final StreamSubscription<AuthState> _authSubscription;
  bool _pendingPasswordRecovery = false;

  void _setPasswordRecovery(bool pending) {
    if (_pendingPasswordRecovery == pending) return;
    _pendingPasswordRecovery = pending;
    if (!_recovery.isClosed) _recovery.add(pending);
  }

  Profile? _mapUser(User? user) {
    if (user == null) return null;
    final meta = user.userMetadata;
    return Profile(
      id: user.id,
      email: user.email,
      displayName: displayNameFromMetadata(meta),
      locale: localeFromMetadata(meta),
    );
  }

  Object? _failureFrom(Object error) {
    if (error is AuthProviderUnavailable || error is AuthBrowserLaunchFailed) {
      return error;
    }
    if (error is AuthException) {
      if (authProviderDisabled(code: error.code, message: error.message)) {
        return const AuthProviderUnavailable();
      }
      if (error.message.isNotEmpty) return AuthFailure(error.message);
    }
    if (error is AuthFailure) return error;
    return null;
  }

  @override
  Profile? get currentUser => _mapUser(_client.auth.currentUser);

  @override
  Stream<Profile?> authState() => _profiles.stream;

  @override
  Stream<Object> authFailures() => _failures.stream;

  @override
  bool get pendingPasswordRecovery => _pendingPasswordRecovery;

  @override
  Stream<bool> passwordRecovery() => _recovery.stream;

  Never _rethrowAuth(Object error, StackTrace stack) {
    if (error is AuthException && error.message.isNotEmpty) {
      Error.throwWithStackTrace(AuthFailure(error.message), stack);
    }
    Error.throwWithStackTrace(error, stack);
  }

  @override
  Future<Profile> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final profile = _mapUser(result.user);
      if (profile == null) {
        throw const AuthFailure('Sign-in succeeded without a session');
      }
      return profile;
    } catch (error, stack) {
      _rethrowAuth(error, stack);
    }
  }

  @override
  Future<SignUpResult> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final result = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          if (displayName != null && displayName.isNotEmpty)
            'display_name': displayName,
          'locale': 'cs',
        },
      );
      if (result.session != null) {
        final profile = _mapUser(result.user ?? result.session?.user);
        if (profile == null) {
          throw const AuthFailure('Sign-up succeeded without a user');
        }
        return SignUpResult(sessionEstablished: true, profile: profile);
      }
      // Email confirmation required: user may exist without a session.
      return SignUpResult(
        sessionEstablished: false,
        profile: _mapUser(result.user),
      );
    } catch (error, stack) {
      _rethrowAuth(error, stack);
    }
  }

  @override
  Future<Profile> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    AuthException? lastAuth;
    for (final type in [OtpType.magiclink, OtpType.signup, OtpType.email]) {
      try {
        final result = await _client.auth.verifyOTP(
          email: email,
          token: token,
          type: type,
        );
        final profile = _mapUser(result.user ?? result.session?.user);
        if (profile == null) {
          throw const AuthFailure('Code verified without a session');
        }
        return profile;
      } on AuthException catch (error) {
        lastAuth = error;
      }
    }
    if (lastAuth != null && lastAuth.message.isNotEmpty) {
      throw AuthFailure(lastAuth.message);
    }
    throw const AuthFailure('Could not verify the email code');
  }

  @override
  Future<void> sendMagicLink({required String email}) async {
    try {
      await _client.auth.signInWithOtp(
        email: email,
        emailRedirectTo: AuthRedirect.forCurrentPlatform(),
        shouldCreateUser: true,
      );
    } catch (error, stack) {
      _rethrowAuth(error, stack);
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: AuthRedirect.forCurrentPlatform(),
      );
    } catch (error, stack) {
      _rethrowAuth(error, stack);
    }
  }

  @override
  Future<void> updatePassword(String password) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: password));
      _setPasswordRecovery(false);
    } catch (error, stack) {
      _rethrowAuth(error, stack);
    }
  }

  @override
  Future<void> signInWithProvider(AuthProvider provider) async {
    try {
      final launched = await _client.auth.signInWithOAuth(
        switch (provider) {
          AuthProvider.google => OAuthProvider.google,
          AuthProvider.apple => OAuthProvider.apple,
        },
        redirectTo: AuthRedirect.forCurrentPlatform(),
        authScreenLaunchMode: kIsWeb
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,
        scopes: provider == AuthProvider.apple ? 'name email' : null,
      );
      if (!launched) throw const AuthBrowserLaunchFailed();
    } on AuthProviderUnavailable {
      rethrow;
    } on AuthBrowserLaunchFailed {
      rethrow;
    } on AuthException catch (error, stack) {
      if (authProviderDisabled(code: error.code, message: error.message)) {
        Error.throwWithStackTrace(AuthProviderUnavailable(provider), stack);
      }
      _rethrowAuth(error, stack);
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const AuthBrowserLaunchFailed(), stack);
    }
  }

  /// Cancels the auth listener. The running app keeps the repository for
  /// the process lifetime; tests can call this.
  Future<void> dispose() async {
    await _authSubscription.cancel();
    await _profiles.close();
    await _failures.close();
    await _recovery.close();
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<void> updateLocale(String locale) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    // Profile first: the auth listener re-reads profiles.locale and would
    // otherwise restore the previous value.
    await _client
        .from('profiles')
        .update({
          'locale': locale,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', userId);
    await _client.auth.updateUser(UserAttributes(data: {'locale': locale}));
  }
}

/// Published challenge plus stops. Place coordinates come from the 0013 FK.
/// Used when `challenge_catalog_v` is not in the local schema yet.
const publishedChallengeDetailSelect =
    '*, challenge_i18n(*), waypoints(*, waypoint_i18n(*), $waypointPlaceEmbed), $storyStepEmbed';

const _waypointSelect = '*, waypoint_i18n(*), $waypointPlaceEmbed';

class SupabaseCatalogRepository implements CatalogRepository {
  SupabaseCatalogRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Challenge>> fetchPublishedChallenges() async {
    final loaded = await _publishedRows();
    return loaded.rows
        .map(challengeFromRow)
        .where((c) => isPubliclyVisible(c.status) && !c.isPromo)
        .toList();
  }

  @override
  Future<List<ChallengeDetail>> fetchPublishedDetails() async {
    final loaded = await _publishedRows();
    final ids = [
      for (final row in loaded.rows)
        if (row['id'] is String) row['id'] as String,
    ];
    final waypoints = loaded.fromView ? await _waypointsFor(ids) : null;
    final storySteps = loaded.fromView ? await _storyStepsFor(ids) : null;
    return [
          for (final row in loaded.rows)
            _detailFromRow(
              row,
              waypoints: loaded.fromView
                  ? waypoints![row['id']] ?? const []
                  : null,
              storySteps: loaded.fromView
                  ? storySteps![row['id']] ?? const []
                  : null,
            ),
        ]
        .where(
          (detail) =>
              isPubliclyVisible(detail.challenge.status) &&
              !detail.challenge.isPromo,
        )
        .toList();
  }

  @override
  Future<ChallengeDetail> fetchChallenge(String id) async {
    final fromView = await _catalogViewRow(id);
    if (fromView != null) {
      final waypoints = await _waypointsFor([id]);
      final storySteps = await _storyStepsFor([id]);
      return _detailFromRow(
        fromView,
        waypoints: waypoints[id] ?? const [],
        storySteps: storySteps[id] ?? const [],
      );
    }
    late final Map<String, dynamic> map;
    try {
      final row = await _client
          .from('challenges')
          .select(publishedChallengeDetailSelect)
          .eq('id', id)
          .eq('status', 'published')
          .single();
      map = Map<String, dynamic>.from(row as Map);
    } on PostgrestException catch (error, stack) {
      if (error.code == 'PGRST116') {
        Error.throwWithStackTrace(ChallengeMissing(id), stack);
      }
      rethrow;
    }
    final overlaid = await _overlayLegacy([map]);
    return _detailFromRow(overlaid.single);
  }

  /// `challenge_catalog_v` when the migration is applied. Null when the
  /// view is missing so callers can read `challenges` + satellites.
  Future<Map<String, dynamic>?> _catalogViewRow(String id) async {
    try {
      final row = await _client
          .from('challenge_catalog_v')
          .select()
          .eq('id', id)
          .eq('status', 'published')
          .maybeSingle();
      if (row == null) throw ChallengeMissing(id);
      return Map<String, dynamic>.from(row);
    } on ChallengeMissing {
      rethrow;
    } on PostgrestException catch (error) {
      if (isMissingSchemaObject(code: error.code, message: error.message)) {
        return null;
      }
      rethrow;
    }
  }

  Future<({List<Map<String, dynamic>> rows, bool fromView})>
  _publishedRows() async {
    try {
      final rows = await _client
          .from('challenge_catalog_v')
          .select()
          .eq('status', 'published')
          .eq('is_promo', false)
          .order('created_at');
      final maps = (rows as List)
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
      return (rows: maps, fromView: true);
    } on PostgrestException catch (error) {
      if (!isMissingSchemaObject(code: error.code, message: error.message)) {
        rethrow;
      }
    }
    final rows = await _client
        .from('challenges')
        .select(publishedChallengeDetailSelect)
        .eq('status', 'published')
        .eq('is_promo', false)
        .order('created_at');
    final maps = (rows as List)
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
    return (rows: await _overlayLegacy(maps), fromView: false);
  }

  Future<List<Map<String, dynamic>>> _overlayLegacy(
    List<Map<String, dynamic>> rows,
  ) async {
    if (rows.isEmpty) return rows;
    final ids = [
      for (final row in rows)
        if (row['id'] is String) row['id'] as String,
    ];
    final forms = await _publishedSatellite(
      'challenge_sale_forms',
      'challenge_id, locale, reward_variant, fapi_form_url, status, valid_from, valid_to',
      ids,
    );
    final prices = await _publishedSatellite(
      'challenge_prices',
      'challenge_id, diploma_price_cents, medal_price_cents, currency, status, valid_from, valid_to',
      ids,
    );
    if (forms == null && prices == null) return rows;
    final locale = await _profileLocale();
    return [
      for (final row in rows)
        overlayChallengeSatellites(
          row,
          locale: locale,
          saleForms: forms ?? const [],
          prices: prices ?? const [],
        ),
    ];
  }

  Future<List<Map<String, dynamic>>?> _publishedSatellite(
    String table,
    String columns,
    List<String> ids,
  ) async {
    if (ids.isEmpty) return const [];
    try {
      final rows = await _client
          .from(table)
          .select(columns)
          .inFilter('challenge_id', ids)
          .eq('status', 'published');
      return (rows as List)
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    } on PostgrestException catch (error) {
      if (isMissingSchemaObject(code: error.code, message: error.message)) {
        return null;
      }
      rethrow;
    }
  }

  Future<String> _profileLocale() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null || userId.isEmpty) return 'cs';
    try {
      final row = await _client
          .from('profiles')
          .select('locale')
          .eq('id', userId)
          .maybeSingle();
      return resolveSessionLocale(
        signedIn: true,
        profileLocale: row?['locale'] as String?,
      );
    } catch (_) {
      return 'cs';
    }
  }

  Future<Map<String, List<Waypoint>>> _waypointsFor(List<String> ids) async {
    if (ids.isEmpty) return const {};
    final rows = await _client
        .from('waypoints')
        .select(_waypointSelect)
        .inFilter('challenge_id', ids)
        .order('sort_order');
    final grouped = <String, List<Waypoint>>{};
    for (final row in (rows as List).whereType<Map>()) {
      final waypoint = waypointFromRow(Map<String, dynamic>.from(row));
      grouped.putIfAbsent(waypoint.challengeId, () => []).add(waypoint);
    }
    return grouped;
  }

  Future<Map<String, List<StoryStep>>> _storyStepsFor(List<String> ids) async {
    if (ids.isEmpty) return const {};
    final rows = await _client
        .from('challenge_story_steps')
        .select('*, challenge_story_step_i18n(*)')
        .inFilter('challenge_id', ids)
        .order('sort_order');
    final grouped = <String, List<StoryStep>>{};
    for (final row in (rows as List).whereType<Map>()) {
      final step = storyStepFromRow(Map<String, dynamic>.from(row));
      if (step == null) continue;
      grouped.putIfAbsent(step.challengeId, () => []).add(step);
    }
    return grouped;
  }

  ChallengeDetail _detailFromRow(
    Map<String, dynamic> map, {
    List<Waypoint>? waypoints,
    List<StoryStep>? storySteps,
  }) {
    final challenge = challengeFromRow(map);
    final resolved =
        waypoints ??
        ((map['waypoints'] as List?) ?? const [])
            .whereType<Map>()
            .map((row) => waypointFromRow(Map<String, dynamic>.from(row)))
            .toList();
    return ChallengeDetail(
      challenge: challenge,
      waypoints: resolved,
      storySteps:
          storySteps ?? storyStepsFromRows(map['challenge_story_steps']),
    );
  }

  @override
  Future<List<PromoStripe>> fetchPublishedPromos({DateTime? now}) async {
    final moment = now ?? DateTime.now().toUtc();
    // Audience (including "zero assignments = everyone") is enforced by
    // list_my_promos / RLS. The client only drops rows outside the window.
    final raw = await _client.rpc('list_my_promos');
    return promosFromRpc(raw)
        .where((promo) => promo.isActiveAt(moment))
        .toList()
      ..sort((a, b) {
        final byOrder = a.sortOrder.compareTo(b.sortOrder);
        if (byOrder != 0) return byOrder;
        return a.id.compareTo(b.id);
      });
  }
}

class SupabaseProgressRepository implements ProgressRepository {
  SupabaseProgressRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<ChallengeProgress?> fetchProgress(String challengeId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    final run = await _runRow(userId, challengeId);
    final waypointRows = await _client
        .from('waypoint_progress')
        .select('waypoint_id, waypoints!inner(challenge_id)')
        .eq('user_id', userId)
        .eq('waypoints.challenge_id', challengeId);
    final completed = <String>{};
    for (final row
        in (waypointRows as List).whereType<Map<String, dynamic>>()) {
      completed.add(row['waypoint_id'] as String);
    }
    if (run == null && completed.isEmpty) return null;
    return progressFromRunRow(
      challengeId,
      run,
      completedWaypointIds: completed,
    );
  }

  @override
  Future<List<ChallengeProgress>> fetchCompleted() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return const [];
    final participations = await _completedRows(
      'challenge_participations',
      'challenge_id, status, started_at, completed_at, duration',
      userId,
    );
    if (participations != null && participations.isNotEmpty) {
      return [
        for (final row in participations)
          progressFromRunRow(row['challenge_id'] as String, row),
      ];
    }
    final legacy = await _completedRows(
      'challenge_progress',
      'challenge_id, status, started_at, completed_at',
      userId,
    );
    final rows = legacy ?? participations ?? const <Map<String, dynamic>>[];
    return [
      for (final row in rows)
        progressFromRunRow(row['challenge_id'] as String, row),
    ];
  }

  @override
  Future<IssuedDiploma?> fetchIssuedDiploma(String challengeId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    const selects = [
      'headline, body, recipient_name, recipient_name_display, challenge_title, completed_at, duration, lang, period_days, revoked_at',
      'headline, body, recipient_name, challenge_title, completed_at, duration, lang, revoked_at',
    ];
    for (var i = 0; i < selects.length; i++) {
      try {
        final row = await _client
            .from('challenge_diplomas')
            .select(selects[i])
            .eq('user_id', userId)
            .eq('challenge_id', challengeId)
            .filter('revoked_at', 'is', null)
            .maybeSingle();
        if (row == null) return null;
        return issuedDiplomaFromRow(
          challengeId,
          Map<String, dynamic>.from(row),
        );
      } on PostgrestException catch (error) {
        final missingRelation = isMissingSchemaObject(
          code: error.code,
          message: error.message,
        );
        final missingColumn = isMissingColumn(
          code: error.code,
          message: error.message,
        );
        if (missingRelation || (missingColumn && i < selects.length - 1)) {
          if (missingRelation && !missingColumn) return null;
          continue;
        }
        rethrow;
      }
    }
    return null;
  }

  /// Participation row when the table exists, otherwise `challenge_progress`.
  /// A missing participation row still checks progress (pre-backfill).
  Future<Map<String, dynamic>?> _runRow(
    String userId,
    String challengeId,
  ) async {
    try {
      final row = await _client
          .from('challenge_participations')
          .select('status, started_at, completed_at, joined_at, duration')
          .eq('user_id', userId)
          .eq('challenge_id', challengeId)
          .maybeSingle();
      if (row != null) return Map<String, dynamic>.from(row);
    } on PostgrestException catch (error) {
      if (!isMissingSchemaObject(code: error.code, message: error.message)) {
        rethrow;
      }
      return _progressRow(userId, challengeId);
    }
    return _progressRow(userId, challengeId);
  }

  Future<Map<String, dynamic>?> _progressRow(
    String userId,
    String challengeId,
  ) async {
    final row = await _client
        .from('challenge_progress')
        .select()
        .eq('user_id', userId)
        .eq('challenge_id', challengeId)
        .maybeSingle();
    if (row == null) return null;
    return Map<String, dynamic>.from(row);
  }

  /// Null when the relation is missing. Empty when the user has no rows.
  Future<List<Map<String, dynamic>>?> _completedRows(
    String table,
    String columns,
    String userId,
  ) async {
    try {
      final rows = await _client
          .from(table)
          .select(columns)
          .eq('user_id', userId)
          .eq('status', 'completed');
      return (rows as List)
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    } on PostgrestException catch (error) {
      if (isMissingSchemaObject(code: error.code, message: error.message) ||
          isMissingColumn(code: error.code, message: error.message)) {
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<ChallengeProgress> verifyWaypoint({
    required String challengeId,
    required String waypointId,
    required String photoPath,
  }) async {
    final raw = await _client.rpc(
      'verify_waypoint',
      params: {'p_waypoint_id': waypointId, 'p_photo_path': photoPath},
    );
    final progress = (await fetchProgress(challengeId))!;
    final payload = raw is Map ? Map<String, dynamic>.from(raw) : const {};
    return ChallengeProgress(
      challengeId: progress.challengeId,
      status: progress.status,
      completedWaypointIds: progress.completedWaypointIds,
      startedAt: progress.startedAt,
      completedAt: progress.completedAt,
      duration: progress.duration,
      nextStoryStepId: _rpcId(payload['next_story_step_id']),
      closingStoryStepId: _rpcId(payload['closing_story_step_id']),
      unlockedWaypointId: _rpcId(payload['unlocked_waypoint_id']),
    );
  }

  String? _rpcId(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty || text == 'null') return null;
    return text;
  }

  @override
  Future<List<ChallengeWaypointPhoto>> fetchChallengePhotos(
    String challengeId,
  ) async {
    // Signed-out clients cannot read the view. When a session exists, the
    // query is not scoped to auth.uid() — the gallery is every user's photos.
    if (_client.auth.currentUser == null) return const [];
    final rows = await _client
        .from('challenge_waypoint_photos')
        .select('challenge_id, waypoint_id, photo_path, completed_at')
        .eq('challenge_id', challengeId)
        .not('photo_path', 'is', null)
        .order('completed_at', ascending: false)
        .order('waypoint_id');
    final photos = <ChallengeWaypointPhoto>[];
    for (final row in (rows as List).whereType<Map<String, dynamic>>()) {
      final path = displayablePhotoPath(row['photo_path'] as String?);
      if (path == null) continue;
      photos.add(
        ChallengeWaypointPhoto(
          challengeId: row['challenge_id'] as String? ?? challengeId,
          waypointId: row['waypoint_id'] as String,
          photoPath: path,
          completedAt: DateTime.parse(row['completed_at'] as String),
        ),
      );
    }
    photos.sort((a, b) {
      final byTime = b.completedAt.compareTo(a.completedAt);
      if (byTime != 0) return byTime;
      return a.waypointId.compareTo(b.waypointId);
    });
    return photos;
  }
}

class SupabasePurchaseRepository implements PurchaseRepository {
  SupabasePurchaseRepository(this._client);

  final SupabaseClient _client;

  Purchase? _fromRow(Map<String, dynamic>? row) {
    if (row == null) return null;
    return Purchase(
      challengeId: row['challenge_id'] as String,
      status: purchaseStatusFromWire(row['status'] as String? ?? 'pending'),
      paidAt: dateTimeFromWire(row['paid_at']),
      rewardVariant: rewardVariantFromWire(row['reward_variant'] as String?),
    );
  }

  @override
  Future<Purchase?> fetchPurchase(String challengeId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    final row = await _client
        .from('purchases')
        .select()
        .eq('user_id', userId)
        .eq('challenge_id', challengeId)
        .maybeSingle();
    return _fromRow(row == null ? null : Map<String, dynamic>.from(row as Map));
  }

  @override
  Future<CheckoutSession> startCheckout(
    String challengeId, {
    RewardVariant? rewardVariant,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey?.trim();
    final response = await _client.functions.invoke(
      'start-fapi-checkout',
      headers: {
        if (key != null && key.isNotEmpty) 'Idempotency-Key': key,
      },
      body: {
        'challenge_id': challengeId,
        if (rewardVariant != null) 'reward_variant': rewardVariant.wire,
        if (key != null && key.isNotEmpty) 'idempotency_key': key,
        if (key != null && key.isNotEmpty) 'order_id': key,
      },
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    final url = data['url'] as String?;
    if (url == null || url.isEmpty) {
      throw StateError('Checkout session did not return a URL');
    }
    final orderId = data['order_id'] as String?;
    return CheckoutSession(
      url: url,
      orderId: orderId == null || orderId.isEmpty ? key : orderId,
    );
  }

  @override
  Future<Purchase?> refreshPurchase(String challengeId) =>
      fetchPurchase(challengeId);

  @override
  Future<FapiOffer> fetchOffer(String challengeId, {String? locale}) async {
    final response = await _client.functions.invoke(
      'fapi-offer',
      body: {'challenge_id': challengeId, 'locale': ?locale},
    );
    final data = response.data;
    if (data is! Map) {
      throw StateError('fapi-offer returned no offer');
    }
    return FapiOffer.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<RedeemCodeResult> redeemChallengeCode({
    required String challengeId,
    required String rawCode,
  }) async {
    final normalized = normalizeRedemptionCode(rawCode);
    if (normalized == null) {
      return const RedeemCodeResult.failure(RedeemCodeError.invalidCode);
    }
    try {
      final response = await _client.functions.invoke(
        'redeem-challenge-code',
        body: {'challenge_id': challengeId, 'code': normalized},
      );
      return _redeemFromBody(response.data);
    } on FunctionException catch (error) {
      final mapped = redeemCodeErrorFromWire(_redeemErrorCode(error));
      if (mapped == null) {
        return const RedeemCodeResult.failure(RedeemCodeError.network);
      }
      if (mapped == RedeemCodeError.alreadyUnlocked) {
        return const RedeemCodeResult.alreadyUnlocked();
      }
      return RedeemCodeResult.failure(mapped);
    } catch (_) {
      return const RedeemCodeResult.failure(RedeemCodeError.network);
    }
  }

  RedeemCodeResult _redeemFromBody(Object? data) {
    if (data is! Map) {
      return const RedeemCodeResult.failure(RedeemCodeError.network);
    }
    final body = Map<String, dynamic>.from(data);
    if (body['ok'] == true) {
      if (body['already_unlocked'] == true) {
        return const RedeemCodeResult.alreadyUnlocked();
      }
      return const RedeemCodeResult.unlocked();
    }
    final mapped = redeemCodeErrorFromWire(body['error'] as String?);
    if (mapped == RedeemCodeError.alreadyUnlocked) {
      return const RedeemCodeResult.alreadyUnlocked();
    }
    return RedeemCodeResult.failure(mapped ?? RedeemCodeError.network);
  }
}

String? _redeemErrorCode(FunctionException error) {
  final details = error.details;
  if (details is Map && details['error'] is String) {
    return details['error'] as String;
  }
  if (details is String && details.isNotEmpty) {
    try {
      final decoded = jsonDecode(details);
      if (decoded is Map && decoded['error'] is String) {
        return decoded['error'] as String;
      }
    } on FormatException {
      return null;
    }
  }
  if (error.status == 429) return 'rate_limited';
  if (error.status == 403) return 'email_mismatch';
  return null;
}

class SupabasePhotoStorage implements PhotoStorage {
  SupabasePhotoStorage(this._client);

  final SupabaseClient _client;
  static const bucket = 'waypoint-photos';

  /// One hour. Image.network caches decoded frames for the screen session.
  static const signedUrlTtlSeconds = 3600;
  static const _signedUrlBatch = 100;

  @override
  Future<String> uploadWaypointPhoto({
    required String userId,
    required String challengeId,
    required String waypointId,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    requireWaypointPhoto(bytes: bytes, mimeType: mimeType);
    final id = const Uuid().v4();
    final ext = waypointPhotoFileExtension(mimeType);
    final path = '$userId/$challengeId/$waypointId/$id.$ext';
    await _client.storage
        .from(bucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: mimeType, upsert: false),
        );
    return path;
  }

  @override
  Future<Map<String, String>> signedUrlsForPhotos(
    List<String> photoPaths,
  ) async {
    final unique = <String>[];
    final seen = <String>{};
    for (final raw in photoPaths) {
      final path = displayablePhotoPath(raw);
      if (path == null) continue;
      if (seen.add(path)) unique.add(path);
    }
    if (unique.isEmpty) return const {};
    final urls = <String, String>{};
    for (var i = 0; i < unique.length; i += _signedUrlBatch) {
      final end = math.min(i + _signedUrlBatch, unique.length);
      final results = await _client.storage
          .from(bucket)
          .createSignedUrlsResult(unique.sublist(i, end), signedUrlTtlSeconds);
      for (final result in results) {
        if (result is SignedUrlSuccess && result.signedUrl.isNotEmpty) {
          urls[result.path] = result.signedUrl;
        }
      }
    }
    return urls;
  }
}
