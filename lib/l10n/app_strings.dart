import 'package:intl/intl.dart';

import '../domain/redemption_code.dart';
import 'local_dates.dart';

/// Custom i18n (cs / en / de) — no generated ARB catalog.
class AppStrings {
  AppStrings(this.locale) : _table = _tables[locale] ?? _tables['en']!;

  final String locale;
  final Map<String, String> _table;

  static const supported = ['cs', 'en', 'de'];

  static const keys = [
    'appName',
    'catalogTitle',
    'catalogEmpty',
    'catalogEmptyHint',
    'catalogSearchHint',
    'catalogFilterOpen',
    'catalogFilterStory',
    'catalogClearFilters',
    'catalogNoMatches',
    'catalogNoMatchesHint',
    'catalogFeatured',
    'catalogLengthShort',
    'catalogLengthMedium',
    'catalogLengthLong',
    'catalogDifficultyEasy',
    'catalogDifficultyNormal',
    'catalogDifficultyHard',
    'signIn',
    'signUp',
    'email',
    'password',
    'signOut',
    'free',
    'paid',
    'unlock',
    'unlockWithStripe',
    'openChallenge',
    'storyChallenge',
    'waypoints',
    'locked',
    'completed',
    'verify',
    'takePhoto',
    'photoRequired',
    'uploading',
    'verified',
    'verifyFailed',
    'routePlanner',
    'hike',
    'bike',
    'distance',
    'elevation',
    'elevationGain',
    'elevationLoss',
    'routeModeWalk',
    'routeModeBike',
    'time',
    'difficulty',
    'openInOsm',
    'diplomaHeadlineDefault',
    'congratulations',
    'language',
    'settings',
    'easy',
    'moderate',
    'hard',
    'expert',
    'challengeLockedPaid',
    'storyLockedHint',
    'storyNextStop',
    'storyFogLocked',
    'missingConfig',
    'errorGeneric',
    'purchasePending',
    'retry',
    'cameraDenied',
    'noAccount',
    'haveAccount',
    'displayName',
    'promoFallbackCta',
    'promoTag',
    'promoDiscountTag',
    'promoValidUntil',
    'promoHoursLeft',
    'promoUnderHour',
    'needAccess',
    'liveCameraOnly',
    'viewDiploma',
    'priceLabel',
    'registerAction',
    'registerTitle',
    'backToSignIn',
    'back',
    'confirmEmailTitle',
    'confirmEmailBody',
    'otpCode',
    'verifyOtp',
    'enterAfterConfirm',
    'continueWithGoogle',
    'continueWithApple',
    'sendMagicLink',
    'authOrDivider',
    'magicLinkSentTitle',
    'magicLinkSentBody',
    'authProviderUnavailable',
    'authProviderUnavailableGeneric',
    'authBrowserFailed',
    'forgotPassword',
    'sendResetLink',
    'forgotPasswordTitle',
    'resetEmailSentBody',
    'setPasswordTitle',
    'newPassword',
    'confirmPassword',
    'savePassword',
    'passwordMismatch',
    'passwordTooShort',
    'showPassword',
    'hidePassword',
    'navLastChallenge',
    'navMap',
    'navProfile',
    'welcomeBack',
    'welcomeNameFallback',
    'lastChallengeEmpty',
    'lastChallengeEmptyHint',
    'lastChallengeMissing',
    'lastChallengeBrowse',
    'mapEmpty',
    'mapEmptyHint',
    'searchHint',
    'filtersTitle',
    'catCity',
    'catNature',
    'catTechnical',
    'catHistorical',
    'viewList',
    'viewMap',
    'detailCta',
    'closeCta',
    'detailPlaceholder',
    'verifyInChallengeHint',
    'gpsChecking',
    'gpsTooFarFallback',
    'gpsDeniedFallback',
    'gpsUnavailableFallback',
    'locateDenied',
    'locateDisabled',
    'mapLoadError',
    'catalogLoadError',
    'placesLoading',
    'placesEmpty',
    'osmAttribution',
    'osmAttributionLong',
    'applyFilters',
    'selectAll',
    'filterChallengeOnly',
    'filterChallengeOnlyEmpty',
    'locateTooltip',
    'zoomIn',
    'zoomOut',
    'listNoChallenge',
    'monumentOne',
    'monumentFew',
    'monumentMany',
    'distanceKmFormat',
    'routeStart',
    'routeStartHint',
    'routeSearch',
    'routeUseGps',
    'routeCustomPlace',
    'routePlacesInChallenge',
    'routeFromPlace',
    'routeDestination',
    'routeChoosePlace',
    'routeNeedTwoPoints',
    'routeLoadFailed',
    'routeGpsFailed',
    'routeGpsDenied',
    'routePlaceNotFound',
    'routeWalking',
    'routeCycling',
    'routeSamePoint',
    'routeElevationFailed',
    'routeNavigate',
    'routeEndNavigation',
    'routeNavigatingWalk',
    'routeNavigatingBike',
    'deadlineCompleteBy',
    'deadlineAfterPayment',
    'rewardTitle',
    'rewardUnlocksAfterComplete',
    'rewardLockedLabel',
    'rewardUnlockDiploma',
    'saveDiploma',
    'diplomaBlurred',
    'diplomaNeedName',
    'diplomaGenerating',
    'diplomaDownload',
    'diplomaShare',
    'diplomaShareInstagram',
    'diplomaShareFacebook',
    'diplomaShareCaption',
    'diplomaShareDownloadedHint',
    'diplomaError',
    'diplomaRevoked',
    'diplomaIncomplete',
    'diplomaLabel',
    'diplomaEditName',
    'diplomaNameFromProfile',
    'diplomaNameEdited',
    'diplomaNameConfirm',
    'diplomaNameInvalid',
    'diplomaNameSave',
    'diplomaNameCancel',
    'joinChallenge',
    'buttonLoading',
    'payDigitalDiploma',
    'payMedalAndDiploma',
    'payCtaFree',
    'payCtaAmount',
    'haveCode',
    'redeemCodeTitle',
    'redeemCodeHelper',
    'redeemCodeHint',
    'redeemCodeUnlock',
    'redeemCodeCancel',
    'redeemCodeSuccess',
    'redeemCodeInvalid',
    'redeemCodeExpired',
    'redeemCodeEmailMismatch',
    'redeemCodeAlreadyUnlocked',
    'redeemCodeRateLimited',
    'redeemCodeNetwork',
    'payPriceFree',
    'payPriceLoading',
    'payPriceUnavailable',
    'payTerms',
    'paymentTitle',
    'paymentLoadingForm',
    'paymentProcessingTitle',
    'paymentProcessingBody',
    'paymentSuccessTitle',
    'paymentSuccessBody',
    'paymentTimeoutBody',
    'paymentBackToChallenge',
    'paymentRetry',
    'paymentLeaveConfirm',
    'paymentLeave',
    'paymentStay',
    'paymentClose',
    'paymentPopupTitle',
    'paymentPopupBody',
    'paymentPopupBlocked',
    'paymentPopupRetry',
    'visitedPlaces',
    'profileCatCity',
    'profileCatNature',
    'profileCatTechnical',
    'profileCatHistorical',
    'completedChallenges',
    'completedChallengesEmpty',
    'challengePhotosTitle',
    'challengePhotosEmpty',
    'showMore',
    'showLess',
    'navLeaderboard',
    'leaderboardTitle',
    'leaderboardMe',
    'leaderboardHowTitle',
    'leaderboardHowBody',
    'leaderboardBreakdown',
    'leaderboardEmpty',
    'leaderboardEmptyBody',
    'leaderboardEmptyHint',
    'leaderboardError',
    'leaderboardRetry',
    'leaderboardNoPoints',
    'leaderboardOpen',
    'pointsOne',
    'pointsFew',
    'pointsMany',
    'buyChallenge',
    'paymentTrust',
    'challengeProgressFormat',
    'verifyDistanceAway',
    'openSettings',
    'errorOfflineHint',
    'continueChallenge',
    'planRoute',
    'addToRoute',
    'cancelRoute',
    'expandMap',
    'deadlinePassed',
    'featuredPrevious',
    'featuredNext',
    'vanderyPlusJoinCta',
    'vanderyPlusBadge',
    'vanderyPlusActiveLine',
    'vanderyPlusActiveUntil',
    'vanderyPlusCanceledUntil',
    'vanderyPlusCancelNote',
    'vanderyPlusTitle',
    'vanderyPlusSubtitle',
    'vanderyPlusMonthly',
    'vanderyPlusPayCta',
    'vanderyPlusLegalGate',
    'vanderyPlusTerms',
    'vanderyPlusPrivacy',
    'vanderyPlusDraftNote',
    'vanderyPlusBenefit',
    'vanderyPlusPrev',
    'vanderyPlusNext',
    'vanderyPlusClose',
    'vanderyPlusVerifying',
    'vanderyPlusActiveToast',
    'vanderyPlusRetryVerify',
    'vanderyPlusRetryHint',
    'vanderyPlusPayFailed',
    'vanderyPlusCancelled',
    'vanderyPlusMapLock',
    'vanderyPlusLocked',
    'vanderyPlusUnlocked',
    'vanderyPlusSlide1Title',
    'vanderyPlusSlide1Body',
    'vanderyPlusSlide2Title',
    'vanderyPlusSlide2Body',
    // Placeholder until Ondřej writes the final slide 3 copy.
    // Must not promise extra or bonus points. 1 place = 1 point.
    'vanderyPlusSlide3Title',
    'vanderyPlusSlide3Body',
    'vanderyPlusSlide4Title',
    'vanderyPlusSlide4Body',
    'savePlace',
    'placeSaved',
  ];

  String t(String key) => _table[key] ?? _tables['en']![key] ?? key;

  String get appName => t('appName');
  String get catalogTitle => t('catalogTitle');
  String get catalogEmpty => t('catalogEmpty');
  String get catalogEmptyHint => t('catalogEmptyHint');
  String get catalogSearchHint => t('catalogSearchHint');
  String get catalogFilterOpen => t('catalogFilterOpen');
  String get catalogFilterStory => t('catalogFilterStory');
  String get catalogClearFilters => t('catalogClearFilters');
  String get catalogNoMatches => t('catalogNoMatches');
  String get catalogNoMatchesHint => t('catalogNoMatchesHint');
  String get catalogFeatured => t('catalogFeatured');
  String get catalogLengthShort => t('catalogLengthShort');
  String get catalogLengthMedium => t('catalogLengthMedium');
  String get catalogLengthLong => t('catalogLengthLong');
  String get catalogDifficultyEasy => t('catalogDifficultyEasy');
  String get catalogDifficultyNormal => t('catalogDifficultyNormal');
  String get catalogDifficultyHard => t('catalogDifficultyHard');
  String get signIn => t('signIn');
  String get signUp => t('signUp');
  String get email => t('email');
  String get password => t('password');
  String get signOut => t('signOut');
  String get free => t('free');
  String get paid => t('paid');
  String get unlock => t('unlock');
  String get unlockWithStripe => t('unlockWithStripe');
  String get openChallenge => t('openChallenge');
  String get storyChallenge => t('storyChallenge');
  String get waypoints => t('waypoints');
  String get locked => t('locked');
  String get completed => t('completed');
  String get verify => t('verify');
  String get takePhoto => t('takePhoto');
  String get photoRequired => t('photoRequired');
  String get uploading => t('uploading');
  String get verified => t('verified');
  String get verifyFailed => t('verifyFailed');
  String get routePlanner => t('routePlanner');
  String get hike => t('hike');
  String get bike => t('bike');
  String get distance => t('distance');
  String get elevation => t('elevation');
  String get elevationGain => t('elevationGain');
  String get elevationLoss => t('elevationLoss');
  String get routeModeWalk => t('routeModeWalk');
  String get routeModeBike => t('routeModeBike');
  String get time => t('time');
  String get difficulty => t('difficulty');
  String get openInOsm => t('openInOsm');
  String get diplomaHeadlineDefault => t('diplomaHeadlineDefault');
  String get congratulations => t('congratulations');
  String get language => t('language');
  String get settings => t('settings');
  String get easy => t('easy');
  String get moderate => t('moderate');
  String get hard => t('hard');
  String get expert => t('expert');
  String get challengeLockedPaid => t('challengeLockedPaid');
  String get storyLockedHint => t('storyLockedHint');
  String get storyNextStop => t('storyNextStop');
  String get storyFogLocked => t('storyFogLocked');
  String get missingConfig => t('missingConfig');
  String get errorGeneric => t('errorGeneric');
  String get purchasePending => t('purchasePending');
  String get retry => t('retry');
  String get cameraDenied => t('cameraDenied');
  String get noAccount => t('noAccount');
  String get haveAccount => t('haveAccount');
  String get displayName => t('displayName');
  String get promoFallbackCta => t('promoFallbackCta');
  String get promoTag => t('promoTag');
  String get promoDiscountTag => t('promoDiscountTag');
  String promoValidUntil(String date) =>
      t('promoValidUntil').replaceAll('{date}', date);
  String promoHoursLeft(int hours) =>
      t('promoHoursLeft').replaceAll('{hours}', '$hours');
  String get promoUnderHour => t('promoUnderHour');
  String get needAccess => t('needAccess');
  String get liveCameraOnly => t('liveCameraOnly');
  String get viewDiploma => t('viewDiploma');
  String get priceLabel => t('priceLabel');
  String get registerAction => t('registerAction');
  String get registerTitle => t('registerTitle');
  String get backToSignIn => t('backToSignIn');
  String get back => t('back');
  String get confirmEmailTitle => t('confirmEmailTitle');
  String get confirmEmailBody => t('confirmEmailBody');
  String get otpCode => t('otpCode');
  String get verifyOtp => t('verifyOtp');
  String get enterAfterConfirm => t('enterAfterConfirm');
  String get continueWithGoogle => t('continueWithGoogle');
  String get continueWithApple => t('continueWithApple');
  String get sendMagicLink => t('sendMagicLink');
  String get authOrDivider => t('authOrDivider');
  String get magicLinkSentTitle => t('magicLinkSentTitle');
  String get magicLinkSentBody => t('magicLinkSentBody');
  String authProviderUnavailable(String provider) =>
      t('authProviderUnavailable').replaceAll('{provider}', provider);
  String get authProviderUnavailableGeneric =>
      t('authProviderUnavailableGeneric');
  String get authBrowserFailed => t('authBrowserFailed');
  String get forgotPassword => t('forgotPassword');
  String get sendResetLink => t('sendResetLink');
  String get forgotPasswordTitle => t('forgotPasswordTitle');
  String get resetEmailSentBody => t('resetEmailSentBody');
  String get setPasswordTitle => t('setPasswordTitle');
  String get newPassword => t('newPassword');
  String get confirmPassword => t('confirmPassword');
  String get savePassword => t('savePassword');
  String get passwordMismatch => t('passwordMismatch');
  String get passwordTooShort => t('passwordTooShort');
  String get showPassword => t('showPassword');
  String get hidePassword => t('hidePassword');
  String get navLastChallenge => t('navLastChallenge');
  String get navMap => t('navMap');
  String get navProfile => t('navProfile');
  String get welcomeBack => t('welcomeBack');
  String get welcomeNameFallback => t('welcomeNameFallback');
  String get lastChallengeEmpty => t('lastChallengeEmpty');
  String get lastChallengeEmptyHint => t('lastChallengeEmptyHint');
  String get lastChallengeMissing => t('lastChallengeMissing');
  String get lastChallengeBrowse => t('lastChallengeBrowse');
  String get mapEmpty => t('mapEmpty');
  String get mapEmptyHint => t('mapEmptyHint');
  String get searchHint => t('searchHint');
  String get filtersTitle => t('filtersTitle');
  String get viewList => t('viewList');
  String get viewMap => t('viewMap');
  String get detailCta => t('detailCta');
  String get closeCta => t('closeCta');
  String get detailPlaceholder => t('detailPlaceholder');
  String get verifyInChallengeHint => t('verifyInChallengeHint');
  String get gpsChecking => t('gpsChecking');
  String get gpsTooFarFallback => t('gpsTooFarFallback');
  String get gpsDeniedFallback => t('gpsDeniedFallback');
  String get gpsUnavailableFallback => t('gpsUnavailableFallback');
  String get locateDenied => t('locateDenied');
  String get locateDisabled => t('locateDisabled');
  String get mapLoadError => t('mapLoadError');
  String get catalogLoadError => t('catalogLoadError');
  String get placesLoading => t('placesLoading');
  String get placesEmpty => t('placesEmpty');
  String get osmAttribution => t('osmAttribution');
  String get osmAttributionLong => t('osmAttributionLong');
  String get applyFilters => t('applyFilters');
  String get selectAll => t('selectAll');
  String get filterChallengeOnly => t('filterChallengeOnly');
  String get filterChallengeOnlyEmpty => t('filterChallengeOnlyEmpty');
  String get locateTooltip => t('locateTooltip');
  String get zoomIn => t('zoomIn');
  String get zoomOut => t('zoomOut');
  String get listNoChallenge => t('listNoChallenge');
  String get monumentOne => t('monumentOne');
  String get monumentFew => t('monumentFew');
  String get monumentMany => t('monumentMany');
  String get routeStart => t('routeStart');
  String get routeStartHint => t('routeStartHint');
  String get routeSearch => t('routeSearch');
  String get routeUseGps => t('routeUseGps');
  String get routeCustomPlace => t('routeCustomPlace');
  String get routePlacesInChallenge => t('routePlacesInChallenge');
  String get routeFromPlace => t('routeFromPlace');
  String get routeDestination => t('routeDestination');
  String get routeChoosePlace => t('routeChoosePlace');
  String get routeNeedTwoPoints => t('routeNeedTwoPoints');
  String get routeLoadFailed => t('routeLoadFailed');
  String get routeGpsFailed => t('routeGpsFailed');
  String get routeGpsDenied => t('routeGpsDenied');
  String get routePlaceNotFound => t('routePlaceNotFound');
  String get routeWalking => t('routeWalking');
  String get routeCycling => t('routeCycling');
  String get routeSamePoint => t('routeSamePoint');
  String get routeElevationFailed => t('routeElevationFailed');
  String get routeNavigate => t('routeNavigate');
  String get routeEndNavigation => t('routeEndNavigation');
  String get routeNavigatingWalk => t('routeNavigatingWalk');
  String get routeNavigatingBike => t('routeNavigatingBike');
  String get deadlineCompleteBy => t('deadlineCompleteBy');
  String get deadlineAfterPayment => t('deadlineAfterPayment');
  String get rewardTitle => t('rewardTitle');
  String get rewardUnlocksAfterComplete => t('rewardUnlocksAfterComplete');
  String get rewardLockedLabel => t('rewardLockedLabel');
  String get rewardUnlockDiploma => t('rewardUnlockDiploma');
  String get saveDiploma => t('saveDiploma');
  String get diplomaBlurred => t('diplomaBlurred');
  String get diplomaNeedName => t('diplomaNeedName');
  String get diplomaGenerating => t('diplomaGenerating');
  String get diplomaDownload => t('diplomaDownload');
  String get diplomaShare => t('diplomaShare');
  String get diplomaShareInstagram => t('diplomaShareInstagram');
  String get diplomaShareFacebook => t('diplomaShareFacebook');
  String diplomaShareCaption(String title) =>
      t('diplomaShareCaption').replaceAll('{title}', title);
  String get diplomaShareDownloadedHint => t('diplomaShareDownloadedHint');
  String get diplomaError => t('diplomaError');
  String get diplomaRevoked => t('diplomaRevoked');
  String get diplomaIncomplete => t('diplomaIncomplete');
  String get diplomaLabel => t('diplomaLabel');
  String get diplomaEditName => t('diplomaEditName');
  String get diplomaNameFromProfile => t('diplomaNameFromProfile');
  String get diplomaNameEdited => t('diplomaNameEdited');
  String get diplomaNameConfirm => t('diplomaNameConfirm');
  String get diplomaNameInvalid => t('diplomaNameInvalid');
  String get diplomaNameSave => t('diplomaNameSave');
  String get diplomaNameCancel => t('diplomaNameCancel');
  String get joinChallenge => t('joinChallenge');
  String get buttonLoading => t('buttonLoading');
  String get payDigitalDiploma => t('payDigitalDiploma');
  String get payMedalAndDiploma => t('payMedalAndDiploma');

  /// Free enroll (0 Kč). Verb plus outcome, shared by both reward CTAs.
  String get payCtaFree => t('payCtaFree');

  /// Paid CTA: localized product name plus price (`Digitální diplom 1 249 Kč`).
  String payCtaAmount(String product, String price) =>
      t('payCtaAmount')
          .replaceAll('{product}', product)
          .replaceAll('{price}', price);

  String get haveCode => t('haveCode');
  String get redeemCodeTitle => t('redeemCodeTitle');
  String get redeemCodeHelper => t('redeemCodeHelper');
  String get redeemCodeHint => t('redeemCodeHint');
  String get redeemCodeUnlock => t('redeemCodeUnlock');
  String get redeemCodeCancel => t('redeemCodeCancel');
  String get redeemCodeSuccess => t('redeemCodeSuccess');
  String get redeemCodeInvalid => t('redeemCodeInvalid');
  String get redeemCodeExpired => t('redeemCodeExpired');
  String get redeemCodeEmailMismatch => t('redeemCodeEmailMismatch');
  String get redeemCodeAlreadyUnlocked => t('redeemCodeAlreadyUnlocked');
  String get redeemCodeRateLimited => t('redeemCodeRateLimited');
  String get redeemCodeNetwork => t('redeemCodeNetwork');

  /// Friendly copy. Invalid, already used, and the wrong challenge share one
  /// sentence so the dialog does not reveal which case it was.
  String redeemCodeError(RedeemCodeError error) => switch (error) {
    RedeemCodeError.invalidCode ||
    RedeemCodeError.alreadyRedeemed ||
    RedeemCodeError.challengeMismatch => redeemCodeInvalid,
    RedeemCodeError.expired => redeemCodeExpired,
    RedeemCodeError.emailMismatch => redeemCodeEmailMismatch,
    RedeemCodeError.alreadyUnlocked => redeemCodeAlreadyUnlocked,
    RedeemCodeError.rateLimited => redeemCodeRateLimited,
    RedeemCodeError.network => redeemCodeNetwork,
  };
  String get payPriceFree => t('payPriceFree');
  String get payPriceLoading => t('payPriceLoading');
  String get payPriceUnavailable => t('payPriceUnavailable');
  String get payTerms => t('payTerms');
  String get paymentTitle => t('paymentTitle');
  String get paymentLoadingForm => t('paymentLoadingForm');
  String get paymentProcessingTitle => t('paymentProcessingTitle');
  String get paymentProcessingBody => t('paymentProcessingBody');
  String get paymentSuccessTitle => t('paymentSuccessTitle');
  String get paymentSuccessBody => t('paymentSuccessBody');
  String get paymentTimeoutBody => t('paymentTimeoutBody');
  String get paymentBackToChallenge => t('paymentBackToChallenge');
  String get paymentRetry => t('paymentRetry');
  String get paymentLeaveConfirm => t('paymentLeaveConfirm');
  String get paymentLeave => t('paymentLeave');
  String get paymentStay => t('paymentStay');
  String get paymentClose => t('paymentClose');
  String get paymentPopupTitle => t('paymentPopupTitle');
  String get paymentPopupBody => t('paymentPopupBody');
  String get paymentPopupBlocked => t('paymentPopupBlocked');
  String get paymentPopupRetry => t('paymentPopupRetry');
  String get visitedPlaces => t('visitedPlaces');
  String get profileCatCity => t('profileCatCity');
  String get profileCatNature => t('profileCatNature');
  String get profileCatTechnical => t('profileCatTechnical');
  String get profileCatHistorical => t('profileCatHistorical');
  String get completedChallenges => t('completedChallenges');
  String get completedChallengesEmpty => t('completedChallengesEmpty');
  String get challengePhotosTitle => t('challengePhotosTitle');
  String get challengePhotosEmpty => t('challengePhotosEmpty');
  String get showMore => t('showMore');
  String get showLess => t('showLess');
  String get navLeaderboard => t('navLeaderboard');
  String get leaderboardTitle => t('leaderboardTitle');
  String get leaderboardMe => t('leaderboardMe');
  String get leaderboardHowTitle => t('leaderboardHowTitle');
  String get leaderboardHowBody => t('leaderboardHowBody');
  String get leaderboardEmpty => t('leaderboardEmpty');
  String get leaderboardEmptyBody => t('leaderboardEmptyBody');
  String get leaderboardEmptyHint => t('leaderboardEmptyHint');
  String get leaderboardError => t('leaderboardError');
  String get leaderboardRetry => t('leaderboardRetry');
  String get leaderboardNoPoints => t('leaderboardNoPoints');
  String get leaderboardOpen => t('leaderboardOpen');
  String get vanderyPlusJoinCta => t('vanderyPlusJoinCta');
  String get vanderyPlusBadge => t('vanderyPlusBadge');
  String get vanderyPlusActiveLine => t('vanderyPlusActiveLine');
  String vanderyPlusActiveUntil(String date) =>
      t('vanderyPlusActiveUntil').replaceAll('{date}', date);
  String vanderyPlusCanceledUntil(String date) =>
      t('vanderyPlusCanceledUntil').replaceAll('{date}', date);

  /// Legal PASS draft, VOP publish Ask first. Not a lawyer sign-off.
  String get vanderyPlusCancelNote => t('vanderyPlusCancelNote');
  String get vanderyPlusTitle => t('vanderyPlusTitle');
  String get vanderyPlusSubtitle => t('vanderyPlusSubtitle');
  String get vanderyPlusMonthly => t('vanderyPlusMonthly');
  String vanderyPlusPayCta(String price) =>
      t('vanderyPlusPayCta').replaceAll('{price}', price);
  String get vanderyPlusLegalGate => t('vanderyPlusLegalGate');
  String get vanderyPlusTerms => t('vanderyPlusTerms');
  String get vanderyPlusPrivacy => t('vanderyPlusPrivacy');
  String get vanderyPlusDraftNote => t('vanderyPlusDraftNote');
  String vanderyPlusBenefit(int index, int total) =>
      t('vanderyPlusBenefit')
          .replaceAll('{k}', '$index')
          .replaceAll('{n}', '$total');
  String get vanderyPlusPrev => t('vanderyPlusPrev');
  String get vanderyPlusNext => t('vanderyPlusNext');
  String get vanderyPlusClose => t('vanderyPlusClose');
  String get vanderyPlusVerifying => t('vanderyPlusVerifying');
  String get vanderyPlusActiveToast => t('vanderyPlusActiveToast');
  String get vanderyPlusRetryVerify => t('vanderyPlusRetryVerify');
  String get vanderyPlusRetryHint => t('vanderyPlusRetryHint');
  String get vanderyPlusPayFailed => t('vanderyPlusPayFailed');
  String get vanderyPlusCancelled => t('vanderyPlusCancelled');
  String get vanderyPlusMapLock => t('vanderyPlusMapLock');
  String get vanderyPlusLocked => t('vanderyPlusLocked');
  String get vanderyPlusUnlocked => t('vanderyPlusUnlocked');
  String get vanderyPlusSlide1Title => t('vanderyPlusSlide1Title');
  String get vanderyPlusSlide1Body => t('vanderyPlusSlide1Body');
  String get vanderyPlusSlide2Title => t('vanderyPlusSlide2Title');
  String get vanderyPlusSlide2Body => t('vanderyPlusSlide2Body');
  String get vanderyPlusSlide3Title => t('vanderyPlusSlide3Title');
  String get vanderyPlusSlide3Body => t('vanderyPlusSlide3Body');
  String get vanderyPlusSlide4Title => t('vanderyPlusSlide4Title');
  String get vanderyPlusSlide4Body => t('vanderyPlusSlide4Body');
  String get pointsOne => t('pointsOne');
  String get pointsFew => t('pointsFew');
  String get pointsMany => t('pointsMany');
  String get buyChallenge => t('buyChallenge');
  String get paymentTrust => t('paymentTrust');
  String get openSettings => t('openSettings');
  String get errorOfflineHint => t('errorOfflineHint');
  String get continueChallenge => t('continueChallenge');
  String get planRoute => t('planRoute');
  String get addToRoute => t('addToRoute');
  String get cancelRoute => t('cancelRoute');
  String get expandMap => t('expandMap');
  String get deadlinePassed => t('deadlinePassed');
  String get featuredPrevious => t('featuredPrevious');
  String get featuredNext => t('featuredNext');
  String get savePlace => t('savePlace');
  String get placeSaved => t('placeSaved');

  /// "Splň do {date}" / "Complete by {date}" / "Abschließen bis {date}".
  String rewardDeadlineLabel(String formattedDate) {
    return switch (locale) {
      'cs' => 'Splň do $formattedDate',
      'de' => 'Abschließen bis $formattedDate',
      _ => 'Complete by $formattedDate',
    };
  }

  /// Suffix when the deadline is within 7 calendar days. Null otherwise.
  String? rewardDaysLeftSuffix(DateTime completeBy, DateTime now) {
    if (rewardDeadlinePassed(completeBy, now)) return null;
    final days = _calendarDaysUntil(completeBy, now);
    if (days > 7) return null;
    return switch (locale) {
      'cs' =>
        '· zbývá $days ${Intl.plural(days, locale: locale, one: 'den', few: 'dny', other: 'dní')}',
      'de' =>
        '· noch $days ${Intl.plural(days, locale: locale, one: 'Tag', other: 'Tage')}',
      _ =>
        '· $days ${Intl.plural(days, locale: locale, one: 'day', other: 'days')} left',
    };
  }

  /// Profile line: "Dokončeno dne {date}" with [DateFormat.yMMMd].
  String completedOnLabel(DateTime date) {
    final formatted = formatLocaleDate(date, locale);
    return switch (locale) {
      'cs' => 'Dokončeno dne $formatted',
      'de' => 'Abgeschlossen am $formatted',
      _ => 'Completed on $formatted',
    };
  }

  bool rewardDeadlinePassed(DateTime completeBy, DateTime now) {
    return now.isAfter(completeBy);
  }

  String routeStopsSummary(int count, double km) {
    final distance = km.toStringAsFixed(1);
    final places = switch (locale) {
      'cs' => Intl.plural(
        count,
        locale: locale,
        one: 'místo',
        few: 'místa',
        other: 'míst',
      ),
      'de' => Intl.plural(count, locale: locale, one: 'Ort', other: 'Orte'),
      _ => Intl.plural(count, locale: locale, one: 'place', other: 'places'),
    };
    return '$count $places · $distance km';
  }

  String challengeProgress(int done, int total) =>
      t('challengeProgressFormat')
          .replaceAll('{done}', '$done')
          .replaceAll('{total}', '$total');

  String verifyDistanceAway(int meters) =>
      t('verifyDistanceAway').replaceAll('{n}', '$meters');

  String leaderboardBreakdown(int places, int challenges) =>
      t('leaderboardBreakdown')
          .replaceAll('{places}', '$places')
          .replaceAll('{challenges}', '$challenges');

  String leaderboardRankLine(int rank, int points) =>
      '#$rank · ${pointsLabel(points)}';

  /// Czech: 1 bod, 2–4 body, otherwise bodů (including 11–14).
  String pointsLabel(int count) {
    final n = count.abs();
    final word = switch (locale) {
      'cs' => _czechPoints(n),
      _ => n == 1 ? pointsOne : pointsMany,
    };
    return '$count $word';
  }

  String _czechPoints(int n) {
    final mod100 = n % 100;
    final mod10 = n % 10;
    if (mod10 == 1 && mod100 != 11) return pointsOne;
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return pointsFew;
    }
    return pointsMany;
  }

  String difficultyLabel(String name) => t(name);

  String monumentNoun(int n) {
    if (locale == 'cs') {
      if (n == 1) return monumentOne;
      if (n >= 2 && n <= 4) return monumentFew;
      return monumentMany;
    }
    return n == 1 ? monumentOne : monumentMany;
  }

  String monumentCount(int n) => '$n ${monumentNoun(n)}';

  /// Metres from `places.elevation_m`, with a space before `m`.
  /// Whole numbers drop the fraction. Czech and German use a decimal comma.
  String formatElevationM(double meters) {
    final rounded = meters.round();
    final whole = (meters - rounded).abs() < 0.05;
    final raw = whole ? '$rounded' : meters.toStringAsFixed(1);
    final useComma = locale == 'cs' || locale == 'de';
    final n = useComma ? raw.replaceAll('.', ',') : raw;
    return '$n m';
  }

  String formatDistanceKm(double km) {
    final useComma = locale == 'cs' || locale == 'de';
    final n = km < 10
        ? (useComma
              ? km.toStringAsFixed(1).replaceAll('.', ',')
              : km.toStringAsFixed(1))
        : km.round().toString();
    return t('distanceKmFormat').replaceFirst('{n}', n);
  }

  static const _tables = <String, Map<String, String>>{
    'en': {
      'appName': 'VANDERY',
      'catalogTitle': 'Challenges',
      'catalogEmpty': 'No published challenges yet.',
      'catalogEmptyHint':
          'Content lives in Supabase CMS. Publish a challenge to see it here.',
      'catalogSearchHint': 'Search challenges',
      'catalogFilterOpen': 'Open',
      'catalogFilterStory': 'Story',
      'catalogClearFilters': 'Clear filters',
      'catalogNoMatches': 'No matches',
      'catalogNoMatchesHint': 'Try different filters or search.',
      'catalogFeatured': 'Featured',
      'catalogLengthShort': 'Short',
      'catalogLengthMedium': 'Medium',
      'catalogLengthLong': 'Long',
      'catalogDifficultyEasy': 'Easy',
      'catalogDifficultyNormal': 'Normal',
      'catalogDifficultyHard': 'Hard',
      'signIn': 'Sign in',
      'signUp': 'Create account',
      'email': 'Email',
      'password': 'Password',
      'signOut': 'Sign out',
      'free': 'Free',
      'paid': 'Paid',
      'unlock': 'Start',
      'unlockWithStripe': 'Unlock with Stripe',
      'openChallenge': 'Open',
      'storyChallenge': 'Story',
      'waypoints': 'Waypoints',
      'locked': 'Locked',
      'completed': 'Completed',
      'verify': 'Verify waypoint',
      'takePhoto': 'Take live photo',
      'photoRequired': 'A live camera photo is required to verify.',
      'uploading': 'Uploading…',
      'verified': 'Verified',
      'verifyFailed': 'Verification failed. Please try again.',
      'routePlanner': 'Route planner',
      'hike': 'Hike',
      'bike': 'Bike',
      'distance': 'Distance',
      'elevation': 'Elevation',
      'elevationGain': 'Ascent',
      'elevationLoss': 'Descent',
      'routeModeWalk': 'Walk',
      'routeModeBike': 'Bike',
      'time': 'Time',
      'difficulty': 'Difficulty',
      'openInOsm': 'Open in OpenStreetMap',
      'diplomaHeadlineDefault': 'Certificate of completion',
      'congratulations': 'You completed this challenge!',
      'language': 'Language',
      'settings': 'Settings',
      'easy': 'Easy',
      'moderate': 'Moderate',
      'hard': 'Hard',
      'expert': 'Expert',
      'challengeLockedPaid': 'Purchase this challenge to access waypoints.',
      'storyLockedHint': 'Complete the previous waypoint to unlock the next.',
      'storyNextStop': 'Next stop',
      'storyFogLocked': 'Verify the previous place first',
      'missingConfig': 'Supabase is not configured. Set SUPABASE_URL and SUPABASE_ANON_KEY via env.',
      'errorGeneric': 'Something went wrong. Please try again.',
      'purchasePending': 'Payment unlocks the challenge and reward',
      'retry': 'Retry',
      'cameraDenied': 'Camera permission is required for verification.',
      'noAccount': 'Need an account? Sign up',
      'haveAccount': 'Already registered? Sign in',
      'displayName': 'Display name',
      'promoFallbackCta': 'Learn more',
      'promoTag': 'Promo',
      'promoDiscountTag': 'Discount',
      'promoValidUntil': 'Valid until {date}',
      'promoHoursLeft': '{hours} h left',
      'promoUnderHour': 'Less than an hour left',
      'needAccess': 'Unlock this challenge to continue.',
      'liveCameraOnly': 'Gallery photos are not accepted.',
      'viewDiploma': 'View diploma',
      'priceLabel': 'Price',
      'registerAction': 'Sign up',
      'registerTitle': 'Create account',
      'backToSignIn': 'Back to sign in',
      'back': 'Back',
      'confirmEmailTitle': 'Confirm your email',
      'confirmEmailBody': 'Open the email we sent and enter the 6-digit code. After you confirm, you can enter the app.',
      'otpCode': '6-digit code',
      'verifyOtp': 'Verify code',
      'enterAfterConfirm': "I've already verified — sign in",
      'continueWithGoogle': 'Continue with Google',
      'continueWithApple': 'Continue with Apple',
      'sendMagicLink': 'Send a link by email',
      'authOrDivider': 'or',
      'magicLinkSentTitle': 'Check your email',
      'magicLinkSentBody':
          'Open the link in the email, or enter the code here.',
      'authProviderUnavailable':
          'Sign-in with {provider} is not switched on yet. Use email.',
      'authProviderUnavailableGeneric':
          'That sign-in method is not switched on yet. Use email.',
      'authBrowserFailed': 'Could not open sign-in. Please try again.',
      'forgotPassword': 'Forgot password?',
      'sendResetLink': 'Send reset link',
      'forgotPasswordTitle': 'Forgot password',
      'resetEmailSentBody': 'We sent a link to your email.',
      'setPasswordTitle': 'New password',
      'newPassword': 'New password',
      'confirmPassword': 'Confirm',
      'savePassword': 'Save',
      'passwordMismatch': 'Passwords do not match.',
      'passwordTooShort': 'Password must be at least 10 characters.',
      'showPassword': 'Show password',
      'hidePassword': 'Hide password',
      'navLastChallenge': 'Last challenge',
      'navMap': 'Map',
      'navProfile': 'Profile',
      'welcomeBack': 'Welcome back',
      'welcomeNameFallback': 'traveler',
      'lastChallengeEmpty': 'You have not opened a challenge yet.',
      'lastChallengeEmptyHint': 'Open a challenge from the catalog or the map and it will show up here.',
      'lastChallengeMissing': 'That challenge is no longer available.',
      'lastChallengeBrowse': 'Browse challenges',
      'mapEmpty': 'No published challenges to show on the map.',
      'mapEmptyHint':
          'When challenges have waypoint coordinates, they will appear here.',
      'searchHint': 'Search city, monument…',
      'filtersTitle': 'Filters',
      'catCity': 'City',
      'catNature': 'Natural monument',
      'catTechnical': 'Technical monument',
      'catHistorical': 'Historical monument',
      'viewList': 'In list',
      'viewMap': 'On map',
      'detailCta': 'Details',
      'closeCta': 'Close',
      'detailPlaceholder': 'Place details are coming soon.',
      'verifyInChallengeHint': 'Verification happens in a challenge.',
      'gpsChecking': 'Checking your location…',
      'gpsTooFarFallback':
          'You are too far from this place. Take a live photo to verify.',
      'gpsDeniedFallback':
          'Location access was denied. Take a live photo to verify.',
      'gpsUnavailableFallback':
          'Location is unavailable. Take a live photo to verify.',
      'locateDenied':
          'Location is unavailable. Allow location access in Settings.',
      'locateDisabled':
          'Location services are off. Turn them on in device settings.',
      'mapLoadError': 'The map could not be loaded.',
      'catalogLoadError': 'Monuments could not be loaded.',
      'placesLoading': 'Loading monuments…',
      'placesEmpty': 'No monuments to show.',
      'osmAttribution': '© OpenStreetMap',
      'osmAttributionLong': '© OpenStreetMap contributors',
      'applyFilters': 'Apply',
      'selectAll': 'Select all',
      'filterChallengeOnly': 'Challenge only',
      'filterChallengeOnlyEmpty': 'No challenge places on this map.',
      'locateTooltip': 'My location',
      'zoomIn': 'Zoom in',
      'zoomOut': 'Zoom out',
      'listNoChallenge': 'Open a challenge to see its places.',
      'monumentOne': 'monument',
      'monumentFew': 'monuments',
      'monumentMany': 'monuments',
      'distanceKmFormat': '{n} km',
      'routeStart': 'Start',
      'routeStartHint': 'Address, place, or lat, lng',
      'routeSearch': 'Search',
      'routeUseGps': 'Use my location',
      'routeCustomPlace': 'Enter a custom place',
      'routePlacesInChallenge': 'Places in this challenge',
      'routeFromPlace': 'Place from this challenge',
      'routeDestination': 'Destination',
      'routeChoosePlace': 'Choose a place',
      'routeNeedTwoPoints':
          'Choose a start and a destination to see walking and cycling routes.',
      'routeLoadFailed': 'Could not load the route.',
      'routeGpsFailed': 'Could not read your location.',
      'routeGpsDenied': 'Location permission was denied.',
      'routePlaceNotFound': 'That place was not found.',
      'routeWalking': 'Walking route',
      'routeCycling': 'Cycling route',
      'routeSamePoint': 'Start and destination must be different.',
      'routeElevationFailed': 'Could not load elevation gain.',
      'routeNavigate': 'Navigate',
      'routeEndNavigation': 'End navigation',
      'routeNavigatingWalk': 'Walking navigation',
      'routeNavigatingBike': 'Cycling navigation',
      'deadlineCompleteBy': 'Complete by',
      'deadlineAfterPayment': 'Deadline after payment',
      'rewardTitle': 'Reward',
      'rewardUnlocksAfterComplete': 'Unlocks when you complete the challenge',
      'rewardLockedLabel': 'The reward unlocks after you pay for the challenge',
      'rewardUnlockDiploma': 'Unlock diploma',
      'saveDiploma': 'Save diploma',
      'diplomaBlurred': 'Preview stays blurred until the diploma is unlocked.',
      'diplomaNeedName': 'Add your name in your profile.',
      'diplomaGenerating': 'Creating the diploma…',
      'diplomaDownload': 'Download',
      'diplomaShare': 'Share',
      'diplomaShareInstagram': 'Instagram',
      'diplomaShareFacebook': 'Facebook',
      'diplomaShareCaption': 'I completed the {title} challenge with VANDERY',
      'diplomaShareDownloadedHint':
          'The image is downloaded. Upload it to Instagram / Facebook.',
      'diplomaError': 'The diploma could not be created.',
      'diplomaRevoked': 'This diploma was revoked.',
      'diplomaIncomplete': 'The diploma opens after you finish the challenge.',
      'diplomaLabel': 'Diploma',
      'diplomaEditName': 'Edit name',
      'diplomaNameFromProfile': 'The name is loaded from the display name in your profile. You can edit it on the diploma once.',
      'diplomaNameEdited': 'The name has been edited',
      'diplomaNameConfirm': "This change can't be made again.",
      'diplomaNameInvalid': 'Enter 1–40 characters and no control characters.',
      'diplomaNameSave': 'Save',
      'diplomaNameCancel': 'Cancel',
      'joinChallenge': 'Accept the challenge',
      'buttonLoading': 'Loading',
      'payDigitalDiploma': 'Digital diploma',
      'payMedalAndDiploma': 'Medal + diploma',
      'payCtaFree': 'Join the challenge',
      'payCtaAmount': '{product} {price}',
      'haveCode': 'I have a code to open the challenge',
      'redeemCodeTitle': 'Enter your code',
      'redeemCodeHelper': 'Code from your vyšlápni.cz purchase…',
      'redeemCodeHint': 'e.g. AB12CD34',
      'redeemCodeUnlock': 'Unlock',
      'redeemCodeCancel': 'Cancel',
      'redeemCodeSuccess': 'Challenge unlocked',
      'redeemCodeInvalid': "That code doesn't work…",
      'redeemCodeExpired': 'This code has expired.',
      'redeemCodeEmailMismatch': 'This code belongs to a different email than the one you’re signed in with.',
      'redeemCodeAlreadyUnlocked': 'This challenge is already unlocked.',
      'redeemCodeRateLimited':
          'Too many attempts. Try again in a little while.',
      'redeemCodeNetwork': 'Could not connect. Try again.',
      'payPriceFree': 'Free',
      'payPriceLoading': 'Loading price…',
      'payPriceUnavailable': 'Price unavailable',
      'payTerms': 'Terms',
      'paymentTitle': 'Payment',
      'paymentLoadingForm': 'Loading payment form…',
      'paymentProcessingTitle': 'Processing payment',
      'paymentProcessingBody': 'Please wait while we confirm your payment.',
      'paymentSuccessTitle': 'Payment confirmed',
      'paymentSuccessBody': 'Your challenge is unlocked.',
      'paymentTimeoutBody':
          "We haven't seen the payment yet. Try refreshing the challenge.",
      'paymentBackToChallenge': 'Back to challenge',
      'paymentRetry': 'Try again',
      'paymentLeaveConfirm': 'Payment is still running. Leave anyway?',
      'paymentLeave': 'Leave',
      'paymentStay': 'Stay',
      'paymentClose': 'Close',
      'paymentPopupTitle': 'Payment opened in a window',
      'paymentPopupBody': 'This payment page cannot be embedded, so it opened in a centered window. Finish paying there — the reward unlocks when the payment is confirmed.',
      'paymentPopupBlocked': 'The browser blocked the payment window. Allow pop-up windows and try again.',
      'paymentPopupRetry': 'Open payment window',
      'visitedPlaces': 'Visited places',
      'profileCatCity': 'City',
      'profileCatNature': 'Nature',
      'profileCatTechnical': 'Technical',
      'profileCatHistorical': 'Historical',
      'completedChallenges': 'Completed challenges',
      'completedChallengesEmpty': 'No completed challenges yet.',
      'challengePhotosTitle': 'Challenge photos',
      'challengePhotosEmpty': 'No photos yet. Be the first to verify a place.',
      'showMore': 'More',
      'showLess': 'Less',
      'navLeaderboard': 'Leaderboard',
      'leaderboardTitle': 'Leaderboard',
      'leaderboardMe': 'Me',
      'leaderboardHowTitle': 'How are points counted?',
      'leaderboardHowBody': '1 point for each place you visit. 3 points for a completed challenge; medium +1, hard +2.',
      'leaderboardBreakdown': 'Places: {places} · Challenges: {challenges}',
      'leaderboardEmpty': 'No one is here yet.',
      'leaderboardEmptyBody':
          'Points are counted from visited places and completed challenges.',
      'leaderboardEmptyHint': 'Visit a place or finish a challenge.',
      'leaderboardError': 'Could not load the leaderboard.',
      'leaderboardRetry': 'Try again',
      'leaderboardNoPoints': 'No points yet',
      'leaderboardOpen': 'View leaderboard',
      'pointsOne': 'point',
      'pointsFew': 'points',
      'pointsMany': 'points',
      'buyChallenge': 'Buy challenge',
      'paymentTrust': 'Payment via FAPI · card/transfer',
      'challengeProgressFormat': '{done}/{total} places',
      'verifyDistanceAway': 'You are {n} m from this place',
      'openSettings': 'Open settings',
      'errorOfflineHint': 'Check your connection and try again.',
      'continueChallenge': 'Continue',
      'planRoute': 'Plan a route',
      'addToRoute': 'Add to route',
      'cancelRoute': 'Cancel',
      'expandMap': 'Expand map',
      'deadlinePassed': 'Deadline passed',
      'featuredPrevious': 'Previous',
      'featuredNext': 'Next',
      'vanderyPlusJoinCta': 'Join VANDERY+',
      'vanderyPlusBadge': 'VANDERY+',
      'vanderyPlusActiveLine': 'Membership active.',
      'vanderyPlusActiveUntil': 'Active until {date}',
      'vanderyPlusCanceledUntil':
          "Active until {date} · cancelled, won't renew",
      'vanderyPlusCancelNote': 'Cancel anytime. Membership stays active until the end of the paid period.',
      'vanderyPlusTitle': 'VANDERY+',
      'vanderyPlusSubtitle': 'Membership for verifying places and rewards.',
      'vanderyPlusMonthly': 'Monthly membership',
      'vanderyPlusPayCta': 'Pay for membership · {price}',
      'vanderyPlusLegalGate': 'Payment runs through a secure checkout.',
      'vanderyPlusTerms': 'Terms and conditions',
      'vanderyPlusPrivacy': 'Privacy policy',
      'vanderyPlusDraftNote':
          'Draft terms. Production payments are not enabled.',
      'vanderyPlusBenefit': 'Benefit {k} of {n}',
      'vanderyPlusPrev': 'Previous benefit',
      'vanderyPlusNext': 'Next benefit',
      'vanderyPlusClose': 'Close',
      'vanderyPlusVerifying': 'Checking membership…',
      'vanderyPlusActiveToast': 'VANDERY+ is active',
      'vanderyPlusRetryVerify': 'Try checking again',
      'vanderyPlusRetryHint': 'Membership is not active yet.',
      'vanderyPlusPayFailed': 'Payment didn’t go through. Try again.',
      'vanderyPlusCancelled': 'Payment was cancelled.',
      'vanderyPlusMapLock': 'Place verification — requires VANDERY+',
      'vanderyPlusLocked': 'Locked',
      'vanderyPlusUnlocked': 'Unlocked',
      'vanderyPlusSlide1Title': 'Unlock place checks right on the map',
      'vanderyPlusSlide1Body': 'Check places from the map itself. Challenge stops still verify without membership.',
      'vanderyPlusSlide2Title': 'Rewards for verified places',
      'vanderyPlusSlide2Body': 'Earn rewards as you verify. Some you see now — others unlock along the way.',
      'vanderyPlusSlide3Title': 'A point on the leaderboard',
      'vanderyPlusSlide3Body': 'Each verified place is one leaderboard point.',
      'vanderyPlusSlide4Title': 'Support the project directly',
      'vanderyPlusSlide4Body':
          'Membership funds VANDERY — new challenges, the map, and rewards.',
      'savePlace': 'Save place',
      'placeSaved': 'Place saved',
    },
    'cs': {
      'appName': 'VANDERY',
      'catalogTitle': 'Výzvy',
      'catalogEmpty': 'Zatím žádné zveřejněné výzvy.',
      'catalogEmptyHint':
          'Obsah žije v Supabase CMS. Zveřejněte výzvu, aby se zde objevila.',
      'catalogSearchHint': 'Hledat výzvy',
      'catalogFilterOpen': 'Otevřené',
      'catalogFilterStory': 'Příběh',
      'catalogClearFilters': 'Zrušit filtry',
      'catalogNoMatches': 'Nic nesedí',
      'catalogNoMatchesHint': 'Uprav filtry nebo hledaný text.',
      'catalogFeatured': 'Vybrané',
      'catalogLengthShort': 'Krátká',
      'catalogLengthMedium': 'Střední',
      'catalogLengthLong': 'Dlouhá',
      'catalogDifficultyEasy': 'Lehká',
      'catalogDifficultyNormal': 'Běžná',
      'catalogDifficultyHard': 'Náročná',
      'signIn': 'Přihlásit se',
      'signUp': 'Vytvořit účet',
      'email': 'E-mail',
      'password': 'Heslo',
      'signOut': 'Odhlásit se',
      'free': 'Zdarma',
      'paid': 'Placené',
      'unlock': 'Začít',
      'unlockWithStripe': 'Odemknout přes Stripe',
      'openChallenge': 'Otevřená',
      'storyChallenge': 'Příběh',
      'waypoints': 'Zastávky',
      'locked': 'Zamčeno',
      'completed': 'Dokončeno',
      'verify': 'Ověřit zastávku',
      'takePhoto': 'Pořídit živou fotku',
      'photoRequired': 'K ověření je nutná živá fotka z fotoaparátu.',
      'uploading': 'Nahrávám…',
      'verified': 'Ověřeno',
      'verifyFailed': 'Ověření se nepovedlo. Zkuste to znovu.',
      'routePlanner': 'Plánovač trasy',
      'hike': 'Pěšky',
      'bike': 'Kolo',
      'distance': 'Vzdálenost',
      'elevation': 'Převýšení',
      'elevationGain': 'Stoupání',
      'elevationLoss': 'Klesání',
      'routeModeWalk': 'Chůze',
      'routeModeBike': 'Kolo',
      'time': 'Čas',
      'difficulty': 'Obtížnost',
      'openInOsm': 'Otevřít v OpenStreetMap',
      'diplomaHeadlineDefault': 'Diplom za dokončení',
      'congratulations': 'Tuto výzvu jste dokončili!',
      'language': 'Jazyk',
      'settings': 'Nastavení',
      'easy': 'Lehká',
      'moderate': 'Střední',
      'hard': 'Těžká',
      'expert': 'Expert',
      'challengeLockedPaid': 'Pro přístup k zastávkám výzvu zakupte.',
      'storyLockedHint': 'Další zastávku odemknete dokončením předchozí.',
      'storyNextStop': 'Další zastávka',
      'storyFogLocked': 'Nejdřív dolož předchozí místo',
      'missingConfig': 'Supabase není nastavené. Doplňte SUPABASE_URL a SUPABASE_ANON_KEY v env.',
      'errorGeneric': 'Něco se pokazilo. Zkuste to znovu.',
      'purchasePending': 'Platbou se otevře výzva a odměna',
      'retry': 'Zkusit znovu',
      'cameraDenied': 'Pro ověření je potřeba oprávnění k fotoaparátu.',
      'noAccount': 'Nemáte účet? Registrace',
      'haveAccount': 'Už máte účet? Přihlášení',
      'displayName': 'Zobrazované jméno',
      'promoFallbackCta': 'Získat výzvu',
      'promoTag': 'Promo',
      'promoDiscountTag': 'Sleva',
      'promoValidUntil': 'Platí do {date}',
      'promoHoursLeft': 'Zbývá {hours} h',
      'promoUnderHour': 'Zbývá méně než hodinu',
      'needAccess': 'Pro pokračování výzvu odemkněte.',
      'liveCameraOnly': 'Fotky z galerie se nepřijímají.',
      'viewDiploma': 'Zobrazit diplom',
      'priceLabel': 'Cena',
      'registerAction': 'Zaregistrovat se',
      'registerTitle': 'Registrace',
      'backToSignIn': 'Zpět k přihlášení',
      'back': 'Zpět',
      'confirmEmailTitle': 'Potvrďte e-mail',
      'confirmEmailBody': 'Otevřete e-mail a zadejte 6místný kód. Až účet potvrdíte, můžete vstoupit do aplikace.',
      'otpCode': '6místný kód',
      'verifyOtp': 'Ověřit kód',
      'enterAfterConfirm': 'Už mám ověřeno — přihlásit',
      'continueWithGoogle': 'Pokračovat přes Google',
      'continueWithApple': 'Pokračovat přes Apple',
      'sendMagicLink': 'Odeslat odkaz e-mailem',
      'authOrDivider': 'nebo',
      'magicLinkSentTitle': 'Zkontrolujte e-mail',
      'magicLinkSentBody': 'Otevřete odkaz v e-mailu, nebo sem zadejte kód.',
      'authProviderUnavailable':
          'Přihlášení přes {provider} zatím není zapnuté. Použijte e-mail.',
      'authProviderUnavailableGeneric':
          'Tento způsob přihlášení zatím není zapnutý. Použijte e-mail.',
      'authBrowserFailed': 'Přihlášení se nepodařilo otevřít. Zkuste to znovu.',
      'forgotPassword': 'Zapomenuté heslo?',
      'sendResetLink': 'Odeslat odkaz na reset',
      'forgotPasswordTitle': 'Zapomenuté heslo',
      'resetEmailSentBody': 'Odkaz jsme poslali na e-mail.',
      'setPasswordTitle': 'Nové heslo',
      'newPassword': 'Nové heslo',
      'confirmPassword': 'Potvrzení',
      'savePassword': 'Uložit',
      'passwordMismatch': 'Hesla se neshodují.',
      'passwordTooShort': 'Heslo musí mít alespoň 10 znaků.',
      'showPassword': 'Zobrazit heslo',
      'hidePassword': 'Skrýt heslo',
      'navLastChallenge': 'Poslední výzva',
      'navMap': 'Mapa',
      'navProfile': 'Profil',
      'welcomeBack': 'Vítej zpět',
      'welcomeNameFallback': 'cestovateli',
      'lastChallengeEmpty': 'Zatím jste neotevřeli žádnou výzvu.',
      'lastChallengeEmptyHint':
          'Otevřete výzvu v katalogu nebo na mapě a objeví se tady.',
      'lastChallengeMissing': 'Poslední výzva už není dostupná.',
      'lastChallengeBrowse': 'Procházet výzvy',
      'mapEmpty': 'Žádné zveřejněné výzvy k zobrazení na mapě.',
      'mapEmptyHint': 'Až budou u výzev souřadnice zastávek, objeví se tady.',
      'searchHint': 'Hledat město, památku…',
      'filtersTitle': 'Filtry',
      'catCity': 'Město',
      'catNature': 'Přírodní památka',
      'catTechnical': 'Technická památka',
      'catHistorical': 'Historická památka',
      'viewList': 'V seznamu',
      'viewMap': 'Na mapě',
      'detailCta': 'Detail',
      'closeCta': 'Zavřít',
      'detailPlaceholder': 'Detail památky připravujeme.',
      'verifyInChallengeHint': 'Ověření je ve výzvě.',
      'gpsChecking': 'Ověřuji polohu…',
      'gpsTooFarFallback':
          'Jste moc daleko od tohoto místa. Ověřte se živou fotkou.',
      'gpsDeniedFallback':
          'Přístup k poloze byl odepřen. Ověřte se živou fotkou.',
      'gpsUnavailableFallback': 'Poloha není dostupná. Ověřte se živou fotkou.',
      'locateDenied':
          'Polohu nelze použít. Povolte přístup k poloze v nastavení.',
      'locateDisabled':
          'Polohové služby jsou vypnuté. Zapněte je v nastavení zařízení.',
      'mapLoadError': 'Mapu se nepodařilo načíst.',
      'catalogLoadError': 'Památky se nepodařilo načíst.',
      'placesLoading': 'Načítám památky…',
      'placesEmpty': 'Žádné památky k zobrazení.',
      'osmAttribution': '© OpenStreetMap',
      'osmAttributionLong': '© přispěvatelé OpenStreetMap',
      'applyFilters': 'Použít',
      'selectAll': 'Vybrat vše',
      'filterChallengeOnly': 'Jen ve výzvě',
      'filterChallengeOnlyEmpty': 'Na mapě nejsou místa z výzvy.',
      'locateTooltip': 'Moje poloha',
      'zoomIn': 'Přiblížit',
      'zoomOut': 'Oddálit',
      'listNoChallenge': 'Otevřete výzvu, abyste viděli její místa.',
      'monumentOne': 'památka',
      'monumentFew': 'památky',
      'monumentMany': 'památek',
      'distanceKmFormat': '{n} km',
      'routeStart': 'Start',
      'routeStartHint': 'Adresa, místo nebo souřadnice',
      'routeSearch': 'Hledat',
      'routeUseGps': 'Použít moji polohu',
      'routeCustomPlace': 'Zadat vlastní místo',
      'routePlacesInChallenge': 'Místa ve výzvě',
      'routeFromPlace': 'Místo z této výzvy',
      'routeDestination': 'Cíl',
      'routeChoosePlace': 'Vyberte místo',
      'routeNeedTwoPoints':
          'Zvolte start a cíl, abyste viděli pěší a cyklistickou trasu.',
      'routeLoadFailed': 'Trasu se nepodařilo načíst.',
      'routeGpsFailed': 'Polohu se nepodařilo zjistit.',
      'routeGpsDenied': 'Přístup k poloze byl odepřen.',
      'routePlaceNotFound': 'Místo se nenašlo.',
      'routeWalking': 'Pěší trasa',
      'routeCycling': 'Cyklistická trasa',
      'routeSamePoint': 'Start a cíl musí být různé.',
      'routeElevationFailed': 'Převýšení se nepodařilo načíst.',
      'routeNavigate': 'Navigovat',
      'routeEndNavigation': 'Ukončit navigaci',
      'routeNavigatingWalk': 'Navigace pěšky',
      'routeNavigatingBike': 'Navigace na kole',
      'deadlineCompleteBy': 'Výzvu splň do',
      'deadlineAfterPayment': 'Termín po zaplacení',
      'rewardTitle': 'Odměna',
      'rewardUnlocksAfterComplete': 'Odemkne se po splnění výzvy',
      'rewardLockedLabel': 'Odměna se odemkne po zaplacení výzvy',
      'rewardUnlockDiploma': 'Odemknout diplom',
      'saveDiploma': 'Uložit diplom',
      'diplomaBlurred': 'Náhled je rozmazaný, dokud diplom není odemčený.',
      'diplomaNeedName': 'Doplň jméno v profilu.',
      'diplomaGenerating': 'Generuji diplom…',
      'diplomaDownload': 'Stáhnout',
      'diplomaShare': 'Sdílet',
      'diplomaShareInstagram': 'Instagram',
      'diplomaShareFacebook': 'Facebook',
      'diplomaShareCaption': 'Zdolal(a) jsem výzvu {title} s VANDERY',
      'diplomaShareDownloadedHint':
          'Obrázek je stažený, nahraj ho na Instagram / Facebook',
      'diplomaError': 'Diplom se nepodařilo vytvořit.',
      'diplomaRevoked': 'Diplom byl odebrán.',
      'diplomaIncomplete': 'Diplom se otevře po dokončení výzvy.',
      'diplomaLabel': 'Diplom',
      'diplomaEditName': 'Upravit jméno',
      'diplomaNameFromProfile': 'Jméno se načítá z tvého zobrazovaného jména v profilu. Na diplomu ho můžeš jednou upravit.',
      'diplomaNameEdited': 'Jméno bylo upraveno',
      'diplomaNameConfirm': 'Tuhle změnu už nepůjde zopakovat.',
      'diplomaNameInvalid': 'Zadej 1–40 znaků bez řídicích znaků.',
      'diplomaNameSave': 'Uložit',
      'diplomaNameCancel': 'Zrušit',
      'joinChallenge': 'Přijmi výzvu',
      'buttonLoading': 'Načítání',
      'payDigitalDiploma': 'Digitální diplom',
      'payMedalAndDiploma': 'Medaile + diplom',
      'payCtaFree': 'Přihlásit se do výzvy',
      'payCtaAmount': '{product} {price}',
      'haveCode': 'Mám kód pro otevření výzvy',
      'redeemCodeTitle': 'Zadej kód',
      'redeemCodeHelper': 'Kód z nákupu na vyšlápni.cz…',
      'redeemCodeHint': 'např. AB12CD34',
      'redeemCodeUnlock': 'Odemknout',
      'redeemCodeCancel': 'Zrušit',
      'redeemCodeSuccess': 'Výzva odemčená',
      'redeemCodeInvalid': 'Kód neplatí…',
      'redeemCodeExpired': 'Tenhle kód už vypršel.',
      'redeemCodeEmailMismatch':
          'Tento kód patří k jinému e-mailu, než se kterým jsi přihlášený.',
      'redeemCodeAlreadyUnlocked': 'Tahle výzva je už odemčená.',
      'redeemCodeRateLimited': 'Moc pokusů. Zkus to znovu za chvíli.',
      'redeemCodeNetwork': 'Nepovedlo se spojit. Zkus to znovu.',
      'payPriceFree': 'Zdarma',
      'payPriceLoading': 'Načítám cenu…',
      'payPriceUnavailable': 'Cena není k dispozici',
      'payTerms': 'Podmínky',
      'paymentTitle': 'Platba',
      'paymentLoadingForm': 'Načítám platební formulář…',
      'paymentProcessingTitle': 'Platba se zpracovává',
      'paymentProcessingBody': 'Chvilku strpení, potvrzujeme platbu.',
      'paymentSuccessTitle': 'Platba potvrzena',
      'paymentSuccessBody':
          'Výzva je odemčená. Můžeš sledovat termín a odměnu.',
      'paymentTimeoutBody': 'Platbu zatím nevidíme. Zkus obnovit výzvu.',
      'paymentBackToChallenge': 'Zpět k výzvě',
      'paymentRetry': 'Zkusit znovu',
      'paymentLeaveConfirm': 'Platba ještě běží. Opravdu odejít?',
      'paymentLeave': 'Odejít',
      'paymentStay': 'Zůstat',
      'paymentClose': 'Zavřít',
      'paymentPopupTitle': 'Platba se otevřela v okně',
      'paymentPopupBody': 'Tuto platební stránku nejde vložit do aplikace, proto se otevřela ve vycentrovaném okně. Dokonči platbu tam — odměna se odemkne po potvrzení platby.',
      'paymentPopupBlocked': 'Prohlížeč platební okno zablokoval. Povol vyskakovací okna a zkus to znovu.',
      'paymentPopupRetry': 'Otevřít platební okno',
      'visitedPlaces': 'Navštívená místa',
      'profileCatCity': 'Město',
      'profileCatNature': 'Příroda',
      'profileCatTechnical': 'Technická',
      'profileCatHistorical': 'Historická',
      'completedChallenges': 'Dokončené výzvy',
      'completedChallengesEmpty': 'Zatím žádná dokončená výzva.',
      'challengePhotosTitle': 'Fotky z výzvy',
      'challengePhotosEmpty': 'Zatím žádná fotka. Ověř místo jako první.',
      'showMore': 'Více',
      'showLess': 'Méně',
      'navLeaderboard': 'Žebříček',
      'leaderboardTitle': 'Žebříček',
      'leaderboardMe': 'Já',
      'leaderboardHowTitle': 'Jak se počítají body?',
      'leaderboardHowBody': '1 bod za každé navštívené místo. 3 body za dokončenou výzvu; střední +1, náročná +2.',
      'leaderboardBreakdown': 'Místa: {places} · Výzvy: {challenges}',
      'leaderboardEmpty': 'Zatím tu nikoho není.',
      'leaderboardEmptyBody':
          'Body se počítají z navštívených míst a dokončených výzev.',
      'leaderboardEmptyHint': 'Navštiv místo nebo dokonči výzvu.',
      'leaderboardError': 'Nepodařilo se načíst žebříček.',
      'leaderboardRetry': 'Zkusit znovu',
      'leaderboardNoPoints': 'Zatím bez bodů',
      'leaderboardOpen': 'Zobrazit žebříček',
      'pointsOne': 'bod',
      'pointsFew': 'body',
      'pointsMany': 'bodů',
      'buyChallenge': 'Koupit výzvu',
      'paymentTrust': 'Platba přes FAPI · karta/převod',
      'challengeProgressFormat': '{done}/{total} míst',
      'verifyDistanceAway': 'Jsi {n} m od místa',
      'openSettings': 'Otevřít nastavení',
      'errorOfflineHint': 'Zkontrolujte připojení a zkuste to znovu.',
      'continueChallenge': 'Pokračovat',
      'planRoute': 'Naplánovat trasu',
      'addToRoute': 'Přidat do trasy',
      'cancelRoute': 'Zrušit',
      'expandMap': 'Zvětšit mapu',
      'deadlinePassed': 'Termín vypršel',
      'featuredPrevious': 'Předchozí',
      'featuredNext': 'Další',
      'vanderyPlusJoinCta': 'Přidej se VANDERY+',
      'vanderyPlusBadge': 'VANDERY+',
      'vanderyPlusActiveLine': 'Členství aktivní.',
      'vanderyPlusActiveUntil': 'Aktivní do {date}',
      'vanderyPlusCanceledUntil': 'Aktivní do {date} · zrušeno, neobnoví se',
      'vanderyPlusCancelNote': 'Zrušit můžeš kdykoli. Členství pak platí do konce zaplaceného období.',
      'vanderyPlusTitle': 'VANDERY+',
      'vanderyPlusSubtitle': 'Členství pro ověřování míst a odměny.',
      'vanderyPlusMonthly': 'Měsíční členství',
      'vanderyPlusPayCta': 'Zaplatit členství · {price}',
      'vanderyPlusLegalGate': 'Platba proběhne přes zabezpečenou bránu.',
      'vanderyPlusTerms': 'Obchodní podmínky',
      'vanderyPlusPrivacy': 'Ochrana osobních údajů',
      'vanderyPlusDraftNote':
          'Pracovní znění podmínek. Produkční platby nejsou zapnuté.',
      'vanderyPlusBenefit': 'Výhoda {k} z {n}',
      'vanderyPlusPrev': 'Předchozí výhoda',
      'vanderyPlusNext': 'Další výhoda',
      'vanderyPlusClose': 'Zavřít',
      'vanderyPlusVerifying': 'Ověřuji členství…',
      'vanderyPlusActiveToast': 'VANDERY+ aktivní',
      'vanderyPlusRetryVerify': 'Zkusit znovu ověřit',
      'vanderyPlusRetryHint': 'Členství ještě není aktivní.',
      'vanderyPlusPayFailed': 'Platba se nepodařila. Zkus to znovu.',
      'vanderyPlusCancelled': 'Platba byla zrušena.',
      'vanderyPlusMapLock': 'Ověření bodu — vyžaduje VANDERY+',
      'vanderyPlusLocked': 'Zamčeno',
      'vanderyPlusUnlocked': 'Odemčeno',
      'vanderyPlusSlide1Title': 'Odemkni ověřování míst přímo z mapy.',
      'vanderyPlusSlide1Body': 'Místa ověříš přímo z mapy. Zastávky výzvy ověřuješ dál i bez členství.',
      'vanderyPlusSlide2Title': 'Odměny za ověřená místa',
      'vanderyPlusSlide2Body': 'Za ověření získáš odměny. Některé uvidíš hned — další odhalíš až cestou.',
      'vanderyPlusSlide3Title': 'Bod do žebříčku',
      'vanderyPlusSlide3Body': 'Každé ověřené místo = bod do žebříčku.',
      'vanderyPlusSlide4Title': 'Podpoříš projekt napřímo',
      'vanderyPlusSlide4Body':
          'Členství jde do rozvoje VANDERY — nových výzev, mapy a odměn.',
      'savePlace': 'Uložit místo',
      'placeSaved': 'Místo je uložené',
    },
    'de': {
      'appName': 'VANDERY',
      'catalogTitle': 'Challenges',
      'catalogEmpty': 'Noch keine veröffentlichten Challenges.',
      'catalogEmptyHint':
          'Inhalte liegen im Supabase-CMS. Veröffentlichen Sie eine Challenge.',
      'catalogSearchHint': 'Challenges suchen',
      'catalogFilterOpen': 'Offen',
      'catalogFilterStory': 'Geschichte',
      'catalogClearFilters': 'Filter zurücksetzen',
      'catalogNoMatches': 'Keine Treffer',
      'catalogNoMatchesHint': 'Andere Filter oder Suche versuchen.',
      'catalogFeatured': 'Ausgewählt',
      'catalogLengthShort': 'Kurz',
      'catalogLengthMedium': 'Mittel',
      'catalogLengthLong': 'Lang',
      'catalogDifficultyEasy': 'Leicht',
      'catalogDifficultyNormal': 'Normal',
      'catalogDifficultyHard': 'Anspruchsvoll',
      'signIn': 'Anmelden',
      'signUp': 'Konto erstellen',
      'email': 'E-Mail',
      'password': 'Passwort',
      'signOut': 'Abmelden',
      'free': 'Kostenlos',
      'paid': 'Kostenpflichtig',
      'unlock': 'Starten',
      'unlockWithStripe': 'Mit Stripe freischalten',
      'openChallenge': 'Offen',
      'storyChallenge': 'Geschichte',
      'waypoints': 'Wegpunkte',
      'locked': 'Gesperrt',
      'completed': 'Abgeschlossen',
      'verify': 'Wegpunkt prüfen',
      'takePhoto': 'Live-Foto aufnehmen',
      'photoRequired': 'Zur Prüfung ist ein Live-Kamerafoto erforderlich.',
      'uploading': 'Wird hochgeladen…',
      'verified': 'Geprüft',
      'verifyFailed':
          'Die Überprüfung ist fehlgeschlagen. Bitte erneut versuchen.',
      'routePlanner': 'Routenplaner',
      'hike': 'Wandern',
      'bike': 'Rad',
      'distance': 'Distanz',
      'elevation': 'Höhenmeter',
      'elevationGain': 'Anstieg',
      'elevationLoss': 'Abstieg',
      'routeModeWalk': 'Gehen',
      'routeModeBike': 'Rad',
      'time': 'Zeit',
      'difficulty': 'Schwierigkeit',
      'openInOsm': 'In OpenStreetMap öffnen',
      'diplomaHeadlineDefault': 'Abschlussdiplom',
      'congratulations': 'Sie haben diese Challenge abgeschlossen!',
      'language': 'Sprache',
      'settings': 'Einstellungen',
      'easy': 'Leicht',
      'moderate': 'Mittel',
      'hard': 'Schwer',
      'expert': 'Experte',
      'challengeLockedPaid':
          'Kaufen Sie diese Challenge, um Wegpunkte zu sehen.',
      'storyLockedHint': 'Schließen Sie den vorherigen Wegpunkt ab, um den nächsten zu öffnen.',
      'storyNextStop': 'Nächster Halt',
      'storyFogLocked': 'Belege zuerst den vorherigen Ort',
      'missingConfig': 'Supabase ist nicht konfiguriert. Setzen Sie SUPABASE_URL und SUPABASE_ANON_KEY per Env.',
      'errorGeneric': 'Etwas ist schiefgelaufen. Bitte erneut versuchen.',
      'purchasePending':
          'Mit der Zahlung werden Challenge und Belohnung freigeschaltet',
      'retry': 'Erneut versuchen',
      'cameraDenied': 'Für die Prüfung ist die Kameraberechtigung nötig.',
      'noAccount': 'Noch kein Konto? Registrieren',
      'haveAccount': 'Bereits registriert? Anmelden',
      'displayName': 'Anzeigename',
      'promoFallbackCta': 'Mehr erfahren',
      'promoTag': 'Promo',
      'promoDiscountTag': 'Rabatt',
      'promoValidUntil': 'Gültig bis {date}',
      'promoHoursLeft': 'Noch {hours} Std.',
      'promoUnderHour': 'Weniger als eine Stunde',
      'needAccess': 'Schalten Sie diese Challenge frei, um fortzufahren.',
      'liveCameraOnly': 'Galerie-Fotos werden nicht akzeptiert.',
      'viewDiploma': 'Diplom ansehen',
      'priceLabel': 'Preis',
      'registerAction': 'Registrieren',
      'registerTitle': 'Konto erstellen',
      'backToSignIn': 'Zurück zur Anmeldung',
      'back': 'Zurück',
      'confirmEmailTitle': 'E-Mail bestätigen',
      'confirmEmailBody': 'Öffnen Sie die E-Mail und geben Sie den 6-stelligen Code ein. Nach der Bestätigung können Sie die App nutzen.',
      'otpCode': '6-stelliger Code',
      'verifyOtp': 'Code prüfen',
      'enterAfterConfirm': 'Schon bestätigt — anmelden',
      'continueWithGoogle': 'Weiter mit Google',
      'continueWithApple': 'Weiter mit Apple',
      'sendMagicLink': 'Link per E-Mail senden',
      'authOrDivider': 'oder',
      'magicLinkSentTitle': 'E-Mail prüfen',
      'magicLinkSentBody': 'Öffnen Sie den Link in der E-Mail, oder geben Sie den Code hier ein.',
      'authProviderUnavailable':
          'Anmeldung mit {provider} ist noch nicht aktiv. Nutzen Sie E-Mail.',
      'authProviderUnavailableGeneric':
          'Diese Anmeldung ist noch nicht aktiv. Nutzen Sie E-Mail.',
      'authBrowserFailed':
          'Die Anmeldung konnte nicht geöffnet werden. Bitte erneut versuchen.',
      'forgotPassword': 'Passwort vergessen?',
      'sendResetLink': 'Link zum Zurücksetzen senden',
      'forgotPasswordTitle': 'Passwort vergessen',
      'resetEmailSentBody': 'Wir haben einen Link an die E-Mail gesendet.',
      'setPasswordTitle': 'Neues Passwort',
      'newPassword': 'Neues Passwort',
      'confirmPassword': 'Bestätigung',
      'savePassword': 'Speichern',
      'passwordMismatch': 'Die Passwörter stimmen nicht überein.',
      'passwordTooShort': 'Das Passwort muss mindestens 10 Zeichen haben.',
      'showPassword': 'Passwort anzeigen',
      'hidePassword': 'Passwort verbergen',
      'navLastChallenge': 'Letzte Challenge',
      'navMap': 'Karte',
      'navProfile': 'Profil',
      'welcomeBack': 'Willkommen zurück',
      'welcomeNameFallback': 'Wanderer',
      'lastChallengeEmpty': 'Sie haben noch keine Challenge geöffnet.',
      'lastChallengeEmptyHint': 'Öffnen Sie eine Challenge im Katalog oder auf der Karte, dann finden Sie sie hier.',
      'lastChallengeMissing': 'Die letzte Challenge ist nicht mehr verfügbar.',
      'lastChallengeBrowse': 'Challenges ansehen',
      'mapEmpty': 'Keine veröffentlichten Challenges auf der Karte.',
      'mapEmptyHint':
          'Sobald Wegpunkte Koordinaten haben, erscheinen sie hier.',
      'searchHint': 'Stadt, Denkmal suchen…',
      'filtersTitle': 'Filter',
      'catCity': 'Stadt',
      'catNature': 'Naturdenkmal',
      'catTechnical': 'Technisches Denkmal',
      'catHistorical': 'Historisches Denkmal',
      'viewList': 'Als Liste',
      'viewMap': 'Auf Karte',
      'detailCta': 'Details',
      'closeCta': 'Schließen',
      'detailPlaceholder': 'Objektdetails folgen.',
      'verifyInChallengeHint': 'Die Prüfung erfolgt in einer Challenge.',
      'gpsChecking': 'Standort wird geprüft…',
      'gpsTooFarFallback':
          'Sie sind zu weit entfernt. Prüfen Sie mit einem Live-Foto.',
      'gpsDeniedFallback':
          'Standortzugriff abgelehnt. Prüfen Sie mit einem Live-Foto.',
      'gpsUnavailableFallback':
          'Standort nicht verfügbar. Prüfen Sie mit einem Live-Foto.',
      'locateDenied': 'Standort nicht nutzbar. Erlauben Sie den Zugriff in den Einstellungen.',
      'locateDisabled': 'Ortungsdienste sind aus. Schalten Sie sie in den Geräteeinstellungen ein.',
      'mapLoadError': 'Die Karte konnte nicht geladen werden.',
      'catalogLoadError': 'Denkmäler konnten nicht geladen werden.',
      'placesLoading': 'Denkmäler werden geladen…',
      'placesEmpty': 'Keine Denkmäler zum Anzeigen.',
      'osmAttribution': '© OpenStreetMap',
      'osmAttributionLong': '© OpenStreetMap-Mitwirkende',
      'applyFilters': 'Übernehmen',
      'selectAll': 'Alle wählen',
      'filterChallengeOnly': 'Nur in der Challenge',
      'filterChallengeOnlyEmpty': 'Keine Challenge-Orte auf dieser Karte.',
      'locateTooltip': 'Mein Standort',
      'zoomIn': 'Vergrößern',
      'zoomOut': 'Verkleinern',
      'listNoChallenge': 'Öffnen Sie eine Challenge, um ihre Orte zu sehen.',
      'monumentOne': 'Denkmal',
      'monumentFew': 'Denkmäler',
      'monumentMany': 'Denkmäler',
      'distanceKmFormat': '{n} km',
      'routeStart': 'Start',
      'routeStartHint': 'Adresse, Ort oder Koordinaten',
      'routeSearch': 'Suchen',
      'routeUseGps': 'Meinen Standort verwenden',
      'routeCustomPlace': 'Eigenen Ort eingeben',
      'routePlacesInChallenge': 'Orte in dieser Challenge',
      'routeFromPlace': 'Ort aus dieser Challenge',
      'routeDestination': 'Ziel',
      'routeChoosePlace': 'Ort wählen',
      'routeNeedTwoPoints':
          'Wählen Sie Start und Ziel, um Fuß- und Radrouten zu sehen.',
      'routeLoadFailed': 'Die Route konnte nicht geladen werden.',
      'routeGpsFailed': 'Standort konnte nicht ermittelt werden.',
      'routeGpsDenied': 'Standortberechtigung wurde verweigert.',
      'routePlaceNotFound': 'Ort wurde nicht gefunden.',
      'routeWalking': 'Fußweg',
      'routeCycling': 'Radweg',
      'routeSamePoint': 'Start und Ziel müssen unterschiedlich sein.',
      'routeElevationFailed': 'Höhenmeter konnten nicht geladen werden.',
      'routeNavigate': 'Navigieren',
      'routeEndNavigation': 'Navigation beenden',
      'routeNavigatingWalk': 'Fußnavigation',
      'routeNavigatingBike': 'Radnavigation',
      'deadlineCompleteBy': 'Erfüllen bis',
      'deadlineAfterPayment': 'Frist nach Zahlung',
      'rewardTitle': 'Belohnung',
      'rewardUnlocksAfterComplete': 'Wird nach Abschluss freigeschaltet',
      'rewardLockedLabel':
          'Die Belohnung wird nach der Zahlung der Challenge freigeschaltet',
      'rewardUnlockDiploma': 'Diplom freischalten',
      'saveDiploma': 'Diplom speichern',
      'diplomaBlurred':
          'Die Vorschau bleibt unscharf, bis das Diplom freigeschaltet ist.',
      'diplomaNeedName': 'Ergänze den Namen im Profil.',
      'diplomaGenerating': 'Diplom wird erstellt…',
      'diplomaDownload': 'Herunterladen',
      'diplomaShare': 'Teilen',
      'diplomaShareInstagram': 'Instagram',
      'diplomaShareFacebook': 'Facebook',
      'diplomaShareCaption':
          'Ich habe die Challenge {title} mit VANDERY geschafft',
      'diplomaShareDownloadedHint': 'Das Bild wurde heruntergeladen. Lade es auf Instagram / Facebook hoch.',
      'diplomaError': 'Das Diplom konnte nicht erstellt werden.',
      'diplomaRevoked': 'Dieses Diplom wurde entzogen.',
      'diplomaIncomplete':
          'Das Diplom öffnet sich nach Abschluss der Challenge.',
      'diplomaLabel': 'Diplom',
      'diplomaEditName': 'Namen bearbeiten',
      'diplomaNameFromProfile': 'Der Name wird aus deinem Anzeigenamen im Profil geladen. Auf dem Diplom kannst du ihn einmal ändern.',
      'diplomaNameEdited': 'Der Name wurde geändert',
      'diplomaNameConfirm': 'Diese Änderung lässt sich nicht wiederholen.',
      'diplomaNameInvalid': 'Gib 1–40 Zeichen ohne Steuerzeichen ein.',
      'diplomaNameSave': 'Speichern',
      'diplomaNameCancel': 'Abbrechen',
      'joinChallenge': 'Nimm die Herausforderung an',
      'buttonLoading': 'Wird geladen',
      'payDigitalDiploma': 'Digitales Diplom',
      'payMedalAndDiploma': 'Medaille + Diplom',
      'payCtaFree': 'Zur Challenge anmelden',
      'payCtaAmount': '{product} {price}',
      'haveCode': 'Ich habe einen Code zum Freischalten',
      'redeemCodeTitle': 'Code eingeben',
      'redeemCodeHelper': 'Code aus deinem Kauf…',
      'redeemCodeHint': 'z. B. AB12CD34',
      'redeemCodeUnlock': 'Freischalten',
      'redeemCodeCancel': 'Abbrechen',
      'redeemCodeSuccess': 'Herausforderung freigeschaltet',
      'redeemCodeInvalid': 'Dieser Code funktioniert nicht…',
      'redeemCodeExpired': 'Dieser Code ist abgelaufen.',
      'redeemCodeEmailMismatch': 'Dieser Code gehört zu einer anderen E-Mail als der, mit der du angemeldet bist.',
      'redeemCodeAlreadyUnlocked':
          'Diese Herausforderung ist bereits freigeschaltet.',
      'redeemCodeRateLimited': 'Zu viele Versuche. Versuche es später erneut.',
      'redeemCodeNetwork': 'Verbindung fehlgeschlagen. Versuche es erneut.',
      'payPriceFree': 'Kostenlos',
      'payPriceLoading': 'Preis wird geladen…',
      'payPriceUnavailable': 'Preis nicht verfügbar',
      'payTerms': 'Bedingungen',
      'paymentTitle': 'Zahlung',
      'paymentLoadingForm': 'Zahlungsformular wird geladen…',
      'paymentProcessingTitle': 'Zahlung wird verarbeitet',
      'paymentProcessingBody': 'Bitte warten Sie auf die Bestätigung.',
      'paymentSuccessTitle': 'Zahlung bestätigt',
      'paymentSuccessBody': 'Deine Challenge ist freigeschaltet.',
      'paymentTimeoutBody': 'Wir sehen die Zahlung noch nicht. Bitte die Challenge aktualisieren.',
      'paymentBackToChallenge': 'Zurück zur Challenge',
      'paymentRetry': 'Erneut versuchen',
      'paymentLeaveConfirm': 'Die Zahlung läuft noch. Wirklich verlassen?',
      'paymentLeave': 'Verlassen',
      'paymentStay': 'Bleiben',
      'paymentClose': 'Schließen',
      'paymentPopupTitle': 'Zahlung in einem Fenster geöffnet',
      'paymentPopupBody': 'Diese Zahlungsseite lässt sich nicht einbetten und wurde deshalb in einem zentrierten Fenster geöffnet. Schließe die Zahlung dort ab — die Belohnung wird nach der Bestätigung freigeschaltet.',
      'paymentPopupBlocked': 'Der Browser hat das Zahlungsfenster blockiert. Erlaube Pop-up-Fenster und versuche es erneut.',
      'paymentPopupRetry': 'Zahlungsfenster öffnen',
      'visitedPlaces': 'Besuchte Orte',
      'profileCatCity': 'Stadt',
      'profileCatNature': 'Natur',
      'profileCatTechnical': 'Technisch',
      'profileCatHistorical': 'Historisch',
      'completedChallenges': 'Abgeschlossene Challenges',
      'completedChallengesEmpty': 'Noch keine abgeschlossene Challenge.',
      'challengePhotosTitle': 'Challenge-Fotos',
      'challengePhotosEmpty': 'Noch keine Fotos. Sei der Erste.',
      'showMore': 'Mehr',
      'showLess': 'Weniger',
      'navLeaderboard': 'Rangliste',
      'leaderboardTitle': 'Rangliste',
      'leaderboardMe': 'Ich',
      'leaderboardHowTitle': 'Wie werden Punkte gezählt?',
      'leaderboardHowBody': '1 Punkt für jeden besuchten Ort. 3 Punkte für eine abgeschlossene Challenge; mittel +1, anspruchsvoll +2.',
      'leaderboardBreakdown': 'Orte: {places} · Challenges: {challenges}',
      'leaderboardEmpty': 'Hier ist noch niemand.',
      'leaderboardEmptyBody': 'Punkte werden aus besuchten Orten und abgeschlossenen Challenges gezählt.',
      'leaderboardEmptyHint':
          'Besuche einen Ort oder schließe eine Challenge ab.',
      'leaderboardError': 'Die Rangliste konnte nicht geladen werden.',
      'leaderboardRetry': 'Erneut versuchen',
      'leaderboardNoPoints': 'Noch keine Punkte',
      'leaderboardOpen': 'Rangliste anzeigen',
      'pointsOne': 'Punkt',
      'pointsFew': 'Punkte',
      'pointsMany': 'Punkte',
      'buyChallenge': 'Challenge kaufen',
      'paymentTrust': 'Zahlung über FAPI · Karte/Überweisung',
      'challengeProgressFormat': '{done}/{total} Orte',
      'verifyDistanceAway': 'Du bist {n} m vom Ort entfernt',
      'openSettings': 'Einstellungen öffnen',
      'errorOfflineHint': 'Prüfe die Verbindung und versuche es erneut.',
      'continueChallenge': 'Weiter',
      'planRoute': 'Route planen',
      'addToRoute': 'Zur Route hinzufügen',
      'cancelRoute': 'Abbrechen',
      'expandMap': 'Karte vergrößern',
      'deadlinePassed': 'Frist abgelaufen',
      'featuredPrevious': 'Zurück',
      'featuredNext': 'Weiter',
      'vanderyPlusJoinCta': 'VANDERY+ beitreten',
      'vanderyPlusBadge': 'VANDERY+',
      'vanderyPlusActiveLine': 'Mitgliedschaft aktiv.',
      'vanderyPlusActiveUntil': 'Aktiv bis {date}',
      'vanderyPlusCanceledUntil':
          'Aktiv bis {date} · gekündigt, keine Verlängerung',
      'vanderyPlusCancelNote': 'Jederzeit kündbar. Die Mitgliedschaft bleibt bis zum Ende des bezahlten Zeitraums aktiv.',
      'vanderyPlusTitle': 'VANDERY+',
      'vanderyPlusSubtitle':
          'Mitgliedschaft zum Bestätigen von Orten und für Belohnungen.',
      'vanderyPlusMonthly': 'Monatliche Mitgliedschaft',
      'vanderyPlusPayCta': 'Mitgliedschaft bezahlen · {price}',
      'vanderyPlusLegalGate': 'Die Zahlung läuft über einen sicheren Checkout.',
      'vanderyPlusTerms': 'Geschäftsbedingungen',
      'vanderyPlusPrivacy': 'Datenschutz',
      'vanderyPlusDraftNote':
          'Entwurfsbedingungen. Produktionszahlungen sind nicht aktiv.',
      'vanderyPlusBenefit': 'Vorteil {k} von {n}',
      'vanderyPlusPrev': 'Vorheriger Vorteil',
      'vanderyPlusNext': 'Nächster Vorteil',
      'vanderyPlusClose': 'Schließen',
      'vanderyPlusVerifying': 'Mitgliedschaft wird geprüft…',
      'vanderyPlusActiveToast': 'VANDERY+ ist aktiv',
      'vanderyPlusRetryVerify': 'Erneut prüfen',
      'vanderyPlusRetryHint': 'Die Mitgliedschaft ist noch nicht aktiv.',
      'vanderyPlusPayFailed': 'Zahlung fehlgeschlagen. Bitte erneut versuchen.',
      'vanderyPlusCancelled': 'Die Zahlung wurde abgebrochen.',
      'vanderyPlusMapLock': 'Ort bestätigen — VANDERY+ erforderlich',
      'vanderyPlusLocked': 'Gesperrt',
      'vanderyPlusUnlocked': 'Freigeschaltet',
      'vanderyPlusSlide1Title': 'Orte direkt auf der Karte freischalten',
      'vanderyPlusSlide1Body': 'Orte prüfst du direkt auf der Karte. Punkte einer Herausforderung prüfst du weiter auch ohne Mitgliedschaft.',
      'vanderyPlusSlide2Title': 'Belohnungen für bestätigte Orte',
      'vanderyPlusSlide2Body': 'Fürs Bestätigen gibt’s Belohnungen. Manche siehst du sofort — andere erst unterwegs.',
      'vanderyPlusSlide3Title': 'Ein Punkt in der Rangliste',
      'vanderyPlusSlide3Body':
          'Jeder bestätigte Ort ist ein Punkt in der Rangliste.',
      'vanderyPlusSlide4Title': 'Das Projekt direkt unterstützen',
      'vanderyPlusSlide4Body': 'Die Mitgliedschaft fließt in VANDERY — neue Herausforderungen, Karte und Belohnungen.',
      'savePlace': 'Ort speichern',
      'placeSaved': 'Ort gespeichert',
    },
  };
}

int _calendarDaysUntil(DateTime completeBy, DateTime now) {
  final end = DateTime(completeBy.year, completeBy.month, completeBy.day);
  final today = DateTime(now.year, now.month, now.day);
  return end.difference(today).inDays;
}
