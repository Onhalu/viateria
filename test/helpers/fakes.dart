import 'dart:async';
import 'dart:typed_data';

import 'package:latlong2/latlong.dart';
import 'package:viateria/data/repositories.dart';
import 'package:viateria/data/route_services.dart';
import 'package:viateria/domain/challenge_photos.dart';
import 'package:viateria/domain/fapi_offer.dart';
import 'package:viateria/domain/redemption_code.dart';
import 'package:viateria/domain/photo_verify.dart';
import 'package:viateria/domain/route_planner.dart';
import 'package:viateria/domain/story_feed.dart';
import 'package:viateria/domain/unlock_rules.dart';
import 'package:viateria/map/place_category.dart';
import 'package:viateria/models/models.dart';

class MemoryAuth implements AuthRepository {
  MemoryAuth({
    this._user,
    this.sessionOnSignUp = true,
    this.unavailableProviders = false,
  });

  Profile? _user;
  final bool sessionOnSignUp;
  final bool unavailableProviders;
  final providers = <AuthProvider>[];
  final magicLinks = <String>[];
  final resetEmails = <String>[];
  final updatedPasswords = <String>[];
  final _controller = StreamController<Profile?>.broadcast();
  final _failures = StreamController<Object>.broadcast();
  final _recovery = StreamController<bool>.broadcast();
  bool _pendingPasswordRecovery = false;

  /// When set, [signIn] throws this instead of creating a session.
  Object? signInError;

  @override
  Stream<Profile?> authState() => _controller.stream;

  @override
  Profile? get currentUser => _user;

  @override
  Future<Profile> signIn({
    required String email,
    required String password,
  }) async {
    final failure = signInError;
    if (failure != null) throw failure;
    _user = Profile(
      id: 'user-1',
      email: email,
      locale: 'cs',
      displayName: 'Ada',
    );
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<SignUpResult> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (!sessionOnSignUp) {
      return SignUpResult(
        sessionEstablished: false,
        profile: Profile(
          id: 'pending',
          email: email,
          locale: 'cs',
          displayName: displayName,
        ),
      );
    }
    final profile = await signIn(email: email, password: password);
    return SignUpResult(sessionEstablished: true, profile: profile);
  }

  @override
  Future<Profile> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    final code = token.trim();
    if (code.length != 6) {
      throw const AuthFailure('Token has expired or is invalid');
    }
    return signIn(email: email, password: 'verified');
  }

  @override
  Future<void> sendMagicLink({required String email}) async {
    magicLinks.add(email);
  }

  @override
  Future<void> signInWithProvider(AuthProvider provider) async {
    providers.add(provider);
    if (unavailableProviders) throw AuthProviderUnavailable(provider);
    _user = Profile(
      id: _user?.id ?? 'user-1',
      email: _user?.email ?? 'ada@example.com',
      displayName: _user?.displayName ?? 'Ada',
      locale: 'cs',
    );
    _controller.add(_user);
  }

  @override
  Stream<Object> authFailures() => _failures.stream;

  void emitFailure(Object error) => _failures.add(error);

  @override
  bool get pendingPasswordRecovery => _pendingPasswordRecovery;

  @override
  Stream<bool> passwordRecovery() => _recovery.stream;

  /// Marks the current session as a password-recovery deep link.
  void beginPasswordRecovery() {
    _pendingPasswordRecovery = true;
    _user ??= const Profile(
      id: 'user-1',
      email: 'ada@example.com',
      locale: 'cs',
    );
    _recovery.add(true);
    _controller.add(_user);
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    resetEmails.add(email);
  }

  @override
  Future<void> updatePassword(String password) async {
    updatedPasswords.add(password);
    _pendingPasswordRecovery = false;
    _recovery.add(false);
    _user ??= const Profile(
      id: 'user-1',
      email: 'ada@example.com',
      locale: 'cs',
    );
    _controller.add(_user);
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _pendingPasswordRecovery = false;
    _recovery.add(false);
    _controller.add(null);
  }

  @override
  Future<void> updateLocale(String locale) async {
    if (_user != null) {
      _user = Profile(
        id: _user!.id,
        email: _user!.email,
        displayName: _user!.displayName,
        locale: locale,
      );
      _controller.add(_user);
    }
  }
}

/// In-memory catalog. Challenges carry both SKU prices
/// (`diplomaPriceCents` / `medalPriceCents`); `priceCents` is the diploma
/// fallback used by catalog cards.
class MemoryCatalog implements CatalogRepository {
  MemoryCatalog({
    List<Challenge>? challenges,
    List<ChallengeDetail>? details,
    List<PromoStripe>? promos,
  }) : challenges = challenges ?? const [],
       details = details ?? const [],
       promos = promos ?? const [];

  final List<Challenge> challenges;
  final List<ChallengeDetail> details;
  final List<PromoStripe> promos;

  /// When set, [fetchPublishedPromos] throws and the catalog continues
  /// without a promo section.
  Object? promosError;

  @override
  Future<List<Challenge>> fetchPublishedChallenges() async => challenges
      .where((c) => isPubliclyVisible(c.status) && !c.isPromo)
      .toList();

  @override
  Future<List<ChallengeDetail>> fetchPublishedDetails() async {
    final published = await fetchPublishedChallenges();
    return [for (final challenge in published) _detailFor(challenge)];
  }

  ChallengeDetail _detailFor(Challenge challenge) {
    for (final detail in details) {
      if (detail.challenge.id == challenge.id) {
        return ChallengeDetail(
          challenge: challenge,
          waypoints: detail.waypoints,
          storySteps: detail.storySteps,
        );
      }
    }
    return ChallengeDetail(challenge: challenge, waypoints: const []);
  }

  Object? fetchChallengeError;

  @override
  Future<ChallengeDetail> fetchChallenge(String id) async {
    final forced = fetchChallengeError;
    if (forced != null) throw forced;
    for (final detail in details) {
      if (detail.challenge.id == id) return detail;
    }
    throw ChallengeMissing(id);
  }

  @override
  Future<List<PromoStripe>> fetchPublishedPromos({DateTime? now}) async {
    final forced = promosError;
    if (forced != null) throw forced;
    final moment = now ?? DateTime.now().toUtc();
    return promos.where((p) => p.isActiveAt(moment)).toList();
  }
}

class MemoryProgress implements ProgressRepository {
  MemoryProgress({this.details = const []});

  final List<ChallengeDetail> details;
  final List<ChallengeWaypointPhoto> photos = [];
  final Map<String, Set<String>> completed = {};
  final Map<String, ChallengeRunStatus> statuses = {};
  Object? fetchProgressError;
  Object? verifyError;

  /// When set, [verifyWaypoint] waits before applying [verifyError] or the
  /// success path. Tests hold this open to observe optimistic GPS pins.
  Future<void>? verifyBarrier;

  static const _rules = UnlockRules();

  @override
  Future<ChallengeProgress?> fetchProgress(String challengeId) async {
    final forced = fetchProgressError;
    if (forced != null) throw forced;
    final ids = completed[challengeId];
    if (ids == null) return null;
    return ChallengeProgress(
      challengeId: challengeId,
      status: statuses[challengeId] ?? ChallengeRunStatus.inProgress,
      completedWaypointIds: {...ids},
      completedAt: statuses[challengeId] == ChallengeRunStatus.completed
          ? DateTime.utc(2026, 9, 7)
          : null,
    );
  }

  @override
  Future<IssuedDiploma?> fetchIssuedDiploma(String challengeId) async => null;

  @override
  Future<List<ChallengeProgress>> fetchCompleted() async {
    final forced = fetchProgressError;
    if (forced != null) throw forced;
    final ids = {...completed.keys, ...statuses.keys};
    return [
      for (final id in ids)
        if (statuses[id] == ChallengeRunStatus.completed)
          ChallengeProgress(
            challengeId: id,
            status: ChallengeRunStatus.completed,
            completedWaypointIds: {...?completed[id]},
            completedAt: DateTime.utc(2026, 9, 7),
          ),
    ];
  }

  @override
  Future<ChallengeProgress> verifyWaypoint({
    required String challengeId,
    required String waypointId,
    required String photoPath,
  }) async {
    final barrier = verifyBarrier;
    if (barrier != null) await barrier;
    final forced = verifyError;
    if (forced != null) throw forced;
    if (photoPath.isEmpty) {
      throw StateError('photo required');
    }
    final detail = details.firstWhere((d) => d.challenge.id == challengeId);
    final done = completed.putIfAbsent(challengeId, () => <String>{});
    final allowed = _rules.canVerifyPhoto(
      mode: detail.challenge.accessMode,
      hasAccess: true,
      orderedWaypoints: detail.orderedWaypoints,
      waypointId: waypointId,
      completedWaypointIds: done,
    );
    if (!allowed) {
      throw StateError('waypoint locked');
    }
    done.add(waypointId);
    if (_rules.isChallengeComplete(
      waypoints: detail.waypoints,
      completedWaypointIds: done,
    )) {
      statuses[challengeId] = ChallengeRunStatus.completed;
    } else {
      statuses[challengeId] = ChallengeRunStatus.inProgress;
    }
    final progress = (await fetchProgress(challengeId))!;
    final hints = storyStepIdsAfterVerify(
      detail: detail,
      verifiedWaypointId: waypointId,
      completedIds: done,
    );
    return ChallengeProgress(
      challengeId: progress.challengeId,
      status: progress.status,
      completedWaypointIds: progress.completedWaypointIds,
      completedAt: progress.completedAt,
      nextStoryStepId: hints.nextStoryStepId,
      closingStoryStepId: hints.closingStoryStepId,
      unlockedWaypointId: hints.unlockedWaypointId,
    );
  }

  @override
  Future<List<ChallengeWaypointPhoto>> fetchChallengePhotos(
    String challengeId,
  ) async {
    final rows =
        [
          for (final row in photos)
            if (row.challengeId == challengeId &&
                displayablePhotoPath(row.photoPath) != null)
              ChallengeWaypointPhoto(
                challengeId: row.challengeId,
                waypointId: row.waypointId,
                photoPath: displayablePhotoPath(row.photoPath)!,
                completedAt: row.completedAt,
              ),
        ]..sort((a, b) {
          final byTime = b.completedAt.compareTo(a.completedAt);
          if (byTime != 0) return byTime;
          return a.waypointId.compareTo(b.waypointId);
        });
    return rows;
  }
}

class MemoryPurchases implements PurchaseRepository {
  MemoryPurchases({
    Map<String, Purchase>? purchases,
    this.completeOnRefresh = true,
    this.offer = memoryFapiOffer,
    this.offerFails = false,
    this.offerGate,
  }) : purchases = purchases ?? {};

  final Map<String, Purchase> purchases;
  var refreshCalls = 0;
  var startCalls = 0;

  /// Keys passed to [startCheckout], in call order. Null when the caller
  /// omitted one.
  final idempotencyKeys = <String?>[];

  /// When set, the next [startCheckout] waits on this future, then clears it.
  Completer<CheckoutSession>? checkoutGate;

  /// When set, the next [startCheckout] throws this and clears it.
  Object? checkoutError;

  /// Widget tests that need the pay CTAs to stay visible after a tap
  /// set this to false. Default true matches the previous auto-pay refresh.
  final bool completeOnRefresh;

  /// Successful `fapi-offer` payload. CMS cents on the challenge are ignored.
  FapiOffer offer;

  /// The Edge function is missing or failed.
  bool offerFails;

  /// While set, [fetchOffer] waits so the pay buttons can show a loading price.
  Completer<FapiOffer>? offerGate;

  /// Normalized codes passed to [redeemChallengeCode], in order.
  final redeemCalls = <({String challengeId, String? normalized})>[];

  /// When set, redeem returns this failure instead of unlocking.
  RedeemCodeError? scriptedRedeemError;

  /// When set, redeem waits so the dialog can show its spinner.
  Completer<void>? redeemDelay;

  @override
  Future<Purchase?> fetchPurchase(String challengeId) async =>
      purchases[challengeId];

  @override
  Future<Purchase?> refreshPurchase(String challengeId) async {
    refreshCalls++;
    final current = purchases[challengeId];
    if (completeOnRefresh &&
        current != null &&
        current.status == PurchaseStatus.pending) {
      return pay(
        challengeId,
        rewardVariant: current.rewardVariant ?? RewardVariant.diploma,
      );
    }
    return current;
  }

  /// Marks the purchase paid and stamps [Purchase.paidAt].
  Purchase pay(
    String challengeId, {
    DateTime? paidAt,
    RewardVariant? rewardVariant = RewardVariant.diploma,
  }) {
    final current = purchases[challengeId];
    final purchase = Purchase(
      challengeId: challengeId,
      status: PurchaseStatus.paid,
      checkoutUrl: current?.checkoutUrl,
      paidAt: paidAt ?? DateTime.now(),
      rewardVariant: rewardVariant ?? current?.rewardVariant,
    );
    purchases[challengeId] = purchase;
    return purchase;
  }

  @override
  Future<CheckoutSession> startCheckout(
    String challengeId, {
    RewardVariant? rewardVariant,
    String? idempotencyKey,
  }) async {
    startCalls++;
    idempotencyKeys.add(idempotencyKey);
    final gate = checkoutGate;
    if (gate != null) {
      checkoutGate = null;
      return gate.future;
    }
    final error = checkoutError;
    if (error != null) {
      checkoutError = null;
      throw error;
    }
    final variant =
        rewardVariant ??
        purchases[challengeId]?.rewardVariant ??
        RewardVariant.diploma;
    final session = CheckoutSession(
      url: fapiCheckoutUrlFor(variant),
      orderId: idempotencyKey,
    );
    purchases[challengeId] = Purchase(
      challengeId: challengeId,
      status: PurchaseStatus.pending,
      checkoutUrl: session.url,
      rewardVariant: variant,
    );
    return session;
  }

  @override
  Future<FapiOffer> fetchOffer(String challengeId, {String? locale}) {
    final gate = offerGate;
    if (gate != null) return gate.future;
    if (offerFails) {
      return Future<FapiOffer>.delayed(
        Duration.zero,
        () => throw StateError('fapi-offer unavailable'),
      );
    }
    return Future.value(offer);
  }

  @override
  Future<RedeemCodeResult> redeemChallengeCode({
    required String challengeId,
    required String rawCode,
  }) async {
    final normalized = normalizeRedemptionCode(rawCode);
    redeemCalls.add((challengeId: challengeId, normalized: normalized));
    final delay = redeemDelay;
    if (delay != null) await delay.future;
    if (normalized == null) {
      return const RedeemCodeResult.failure(RedeemCodeError.invalidCode);
    }
    final scripted = scriptedRedeemError;
    if (scripted != null) {
      if (scripted == RedeemCodeError.alreadyUnlocked) {
        return const RedeemCodeResult.alreadyUnlocked();
      }
      return RedeemCodeResult.failure(scripted);
    }
    final current = purchases[challengeId];
    if (current != null && current.isPaid) {
      return const RedeemCodeResult.alreadyUnlocked();
    }
    pay(challengeId, rewardVariant: RewardVariant.medalAndDiploma);
    return const RedeemCodeResult.unlocked();
  }
}

/// Default FAPI offer used by widget tests. Not a CMS price.
const memoryFapiOffer = FapiOffer(
  diploma: FapiOfferVariant(
    priceCents: 499,
    currency: 'eur',
    termsUrl: 'https://form.fapi.cz/terms',
    terms: [
      FapiOfferTerm(
        text: 'Obchodní podmínky',
        url: 'https://form.fapi.cz/terms',
      ),
    ],
  ),
  medal: FapiOfferVariant(
    priceCents: 900,
    currency: 'eur',
    termsUrl: 'https://form.fapi.cz/terms',
  ),
);

/// Fake FAPI form URLs returned by [MemoryPurchases.startCheckout].
String fapiCheckoutUrlFor(RewardVariant variant) => switch (variant) {
  RewardVariant.diploma => 'https://form.fapi.cz/diploma-test',
  RewardVariant.medalAndDiploma => 'https://form.fapi.cz/medal-test',
};

class MemoryPhotos implements PhotoStorage {
  final List<String> uploaded = [];
  final List<List<String>> signedPhotoCalls = [];

  @override
  Future<String> uploadWaypointPhoto({
    required String userId,
    required String challengeId,
    required String waypointId,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    requireWaypointPhoto(bytes: bytes, mimeType: mimeType);
    final ext = waypointPhotoFileExtension(mimeType);
    final path = '$userId/$challengeId/$waypointId/photo.$ext';
    uploaded.add(path);
    return path;
  }

  @override
  Future<Map<String, String>> signedUrlsForPhotos(
    List<String> photoPaths,
  ) async {
    signedPhotoCalls.add(List<String>.from(photoPaths));
    final urls = <String, String>{};
    for (final path in photoPaths) {
      final displayable = displayablePhotoPath(path);
      if (displayable == null) continue;
      urls[displayable] =
          'https://photos.test/${Uri.encodeComponent(displayable)}';
    }
    return urls;
  }
}

class MemoryCapture implements PhotoCapture {
  MemoryCapture({this.photo});

  LivePhoto? photo;

  @override
  Future<LivePhoto?> captureLivePhoto() async => photo;
}

ChallengeDetail sampleOpenChallenge({String? coverImageUrl, String? blurHash}) {
  final challenge = Challenge(
    id: 'open-1',
    slug: 'open-trail',
    accessMode: AccessMode.open,
    pricingType: PricingType.free,
    priceCents: 0,
    diplomaPriceCents: 0,
    medalPriceCents: 0,
    currency: 'eur',
    status: PublishStatus.published,
    countryCode: 'CZ',
    coverImageUrl: coverImageUrl,
    blurHash: blurHash,
    translations: [
      LocalizedText(
        locale: 'en',
        title: 'Open trail',
        description: 'Visit any stop',
      ),
      LocalizedText(locale: 'cs', title: 'Otevřená stezka', description: ''),
      LocalizedText(locale: 'de', title: 'Offener Pfad', description: ''),
    ],
  );
  final waypoints = [
    const Waypoint(
      id: 'ow-1',
      challengeId: 'open-1',
      sortOrder: 0,
      lat: 50.08,
      lng: 14.42,
      elevationM: 200,
      category: PlaceCategory.city,
      translations: [LocalizedText(locale: 'en', title: 'Start')],
    ),
    const Waypoint(
      id: 'ow-2',
      challengeId: 'open-1',
      sortOrder: 1,
      lat: 50.09,
      lng: 14.43,
      elevationM: 280,
      category: PlaceCategory.nature,
      translations: [LocalizedText(locale: 'en', title: 'Ridge')],
    ),
  ];
  return ChallengeDetail(challenge: challenge, waypoints: waypoints);
}

ChallengeDetail sampleStoryChallenge({String? coverImageUrl}) {
  final challenge = Challenge(
    id: 'story-1',
    slug: 'story-trail',
    accessMode: AccessMode.story,
    pricingType: PricingType.paid,
    priceCents: 499,
    diplomaPriceCents: 499,
    medalPriceCents: 900,
    currency: 'eur',
    fapiFormUrlDiploma: 'https://form.fapi.cz/diploma-test',
    fapiFormUrlMedal: 'https://form.fapi.cz/medal-test',
    status: PublishStatus.published,
    countryCode: 'SK',
    coverImageUrl: coverImageUrl,
    translations: [
      LocalizedText(
        locale: 'en',
        title: 'Story trail',
        description: 'Unlock in order',
        diplomaHeadline: 'Story master',
      ),
    ],
  );
  final waypoints = [
    const Waypoint(
      id: 'sw-1',
      challengeId: 'story-1',
      sortOrder: 0,
      lat: 48.97,
      lng: 14.47,
      elevationM: 400,
      translations: [LocalizedText(locale: 'en', title: 'Gate')],
    ),
    const Waypoint(
      id: 'sw-2',
      challengeId: 'story-1',
      sortOrder: 1,
      lat: 48.98,
      lng: 14.48,
      elevationM: 520,
      translations: [LocalizedText(locale: 'en', title: 'Tower')],
    ),
  ];
  return ChallengeDetail(challenge: challenge, waypoints: waypoints);
}

PromoStripe samplePromo() {
  return PromoStripe(
    id: 'promo-1',
    status: PublishStatus.published,
    sortOrder: 0,
    challengeId: 'open-1',
    translations: const [
      LocalizedText(
        locale: 'en',
        title: 'Weekend hike',
        subtitle: 'Start this week',
        ctaLabel: 'Go',
      ),
    ],
  );
}

class MemoryRoutingClient implements RoutingClient {
  MemoryRoutingClient({this.fail = false});

  var fail = false;

  @override
  Future<RoutedPath> route({
    required TravelMode mode,
    required LatLng start,
    required LatLng end,
  }) async {
    if (fail) throw const RoutingFailure('memory fail');
    return RoutedPath(
      points: [start, LatLng(start.latitude + 0.001, start.longitude), end],
      distanceMeters: mode == TravelMode.bike ? 1200 : 1600,
      duration: Duration(minutes: mode == TravelMode.bike ? 4 : 18),
    );
  }
}

class MemoryGeocoder implements PlaceGeocoder {
  MemoryGeocoder({this.places = const {}});

  final Map<String, RouteEndpoint> places;

  @override
  Future<RouteEndpoint?> findPlace(String query, {LatLng? near}) async {
    final parsed = parseCoordinateQuery(query);
    if (parsed != null) return parsed;
    final key = query.trim().toLowerCase();
    return places[key];
  }
}

class MemoryDeviceLocation implements DeviceLocation {
  MemoryDeviceLocation({this.point, this.error});

  RouteEndpoint? point;
  Object? error;

  @override
  Future<RouteEndpoint> current() async {
    final thrown = error;
    if (thrown != null) throw thrown;
    return point ?? const RouteEndpoint(lat: 50.07, lng: 14.41, label: 'GPS');
  }
}

class MemoryElevationLookup implements ElevationLookup {
  MemoryElevationLookup({this.fail = false, this.gainStep = 15});

  var fail = false;
  double gainStep;

  @override
  Future<List<double?>> lookup(List<LatLng> points) async {
    if (fail) throw const RoutingFailure('elevation fail');
    return [for (var i = 0; i < points.length; i++) 200 + i * gainStep];
  }
}
