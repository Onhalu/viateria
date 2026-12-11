import 'dart:async';
import 'dart:typed_data';

import '../domain/fapi_offer.dart';
import '../domain/photo_verify.dart';
import '../domain/redemption_code.dart';
import '../models/models.dart';
import 'repositories.dart';

/// Used only when env is missing. Catalog/auth are not reached because
/// [MissingConfigScreen] is shown first.
class UnconfiguredAuth implements AuthRepository {
  @override
  Stream<Profile?> authState() => Stream<Profile?>.value(null);

  @override
  Profile? get currentUser => null;

  @override
  Future<Profile> signIn({required String email, required String password}) {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<SignUpResult> signUp({
    required String email,
    required String password,
    String? displayName,
  }) {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<Profile> verifyEmailOtp({
    required String email,
    required String token,
  }) {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<void> sendMagicLink({required String email}) {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<void> signInWithProvider(AuthProvider provider) {
    throw StateError('Supabase is not configured');
  }

  @override
  Stream<Object> authFailures() => const Stream<Object>.empty();

  @override
  bool get pendingPasswordRecovery => false;

  @override
  Stream<bool> passwordRecovery() => const Stream<bool>.empty();

  @override
  Future<void> sendPasswordReset({required String email}) {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<void> updatePassword(String password) {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<void> updateLocale(String locale) async {}
}

class UnconfiguredCatalog implements CatalogRepository {
  @override
  Future<ChallengeDetail> fetchChallenge(String id) async {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<List<Challenge>> fetchPublishedChallenges() async => const [];

  @override
  Future<List<ChallengeDetail>> fetchPublishedDetails() async => const [];

  @override
  Future<List<PromoStripe>> fetchPublishedPromos({DateTime? now}) async =>
      const [];
}

class UnconfiguredProgress implements ProgressRepository {
  @override
  Future<ChallengeProgress?> fetchProgress(String challengeId) async => null;

  @override
  Future<List<ChallengeProgress>> fetchCompleted() async => const [];

  @override
  Future<IssuedDiploma?> fetchIssuedDiploma(String challengeId) async => null;

  @override
  Future<ChallengeProgress> verifyWaypoint({
    required String challengeId,
    required String waypointId,
    required String photoPath,
  }) {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<List<ChallengeWaypointPhoto>> fetchChallengePhotos(
    String challengeId,
  ) async => const [];
}

class UnconfiguredPurchases implements PurchaseRepository {
  @override
  Future<Purchase?> fetchPurchase(String challengeId) async => null;

  @override
  Future<Purchase?> refreshPurchase(String challengeId) async => null;

  @override
  Future<CheckoutSession> startCheckout(
    String challengeId, {
    RewardVariant? rewardVariant,
    String? idempotencyKey,
  }) {
    throw StateError('Checkout is not configured');
  }

  @override
  Future<FapiOffer> fetchOffer(String challengeId, {String? locale}) {
    throw StateError('fapi-offer is not configured');
  }

  @override
  Future<RedeemCodeResult> redeemChallengeCode({
    required String challengeId,
    required String rawCode,
  }) async {
    return const RedeemCodeResult.failure(RedeemCodeError.network);
  }
}

class UnconfiguredPhotos implements PhotoStorage {
  @override
  Future<String> uploadWaypointPhoto({
    required String userId,
    required String challengeId,
    required String waypointId,
    required Uint8List bytes,
    required String mimeType,
  }) {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<Map<String, String>> signedUrlsForPhotos(
    List<String> photoPaths,
  ) async {
    if (photoPaths.isEmpty) return const {};
    throw StateError('Supabase is not configured');
  }
}

class UnconfiguredCapture implements PhotoCapture {
  @override
  Future<LivePhoto?> captureLivePhoto() async => null;
}
