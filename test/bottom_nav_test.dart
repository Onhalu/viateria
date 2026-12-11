import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viateria/app.dart';
import 'package:viateria/config/app_config.dart';
import 'package:viateria/data/app_services.dart';
import 'package:viateria/data/diploma_client.dart';
import 'package:viateria/data/repositories.dart';
import 'package:viateria/data/route_services.dart';
import 'package:viateria/data/last_opened_challenge.dart';
import 'package:viateria/l10n/app_strings.dart';
import 'package:viateria/l10n/locale_controller.dart';
import 'package:viateria/map/place_catalog.dart';
import 'package:viateria/models/models.dart';
import 'package:viateria/ui/screens/catalog_screen.dart';
import 'package:viateria/ui/screens/last_challenge_screen.dart';
import 'package:viateria/ui/screens/profile_screen.dart';
import 'package:viateria/ui/widgets/app_shell.dart';
import 'package:viateria/theme/brand_colors.dart';
import 'package:viateria/ui/widgets/catalog_filters.dart';
import 'package:viateria/ui/widgets/catalog_welcome_header.dart';

import 'helpers/catalog_finders.dart';
import 'helpers/fakes.dart';

AppServices buildServices({
  List<Challenge>? challenges,
  List<PromoStripe>? promos,
  List<ChallengeDetail>? details,
  MemoryCatalog? catalog,
  MemoryProgress? progress,
  MemoryPurchases? purchases,
  Profile? user,
  bool configured = true,
  LeaderboardRepository? leaderboard,
  PlaceCatalog? places,
  DiplomaClient? diplomas,
  RoutingClient? routing,
  ElevationLookup? elevation,
  DeviceLocation? deviceLocation,
}) {
  final open = sampleOpenChallenge();
  final story = sampleStoryChallenge();
  final draft = Challenge(
    id: 'draft-1',
    slug: 'hidden',
    accessMode: AccessMode.open,
    pricingType: PricingType.free,
    priceCents: 0,
    currency: 'eur',
    status: PublishStatus.draft,
    translations: const [
      LocalizedText(locale: 'en', title: 'Hidden draft', description: ''),
    ],
  );
  final resolvedDetails = details ?? [open, story];
  return AppServices(
    config: AppConfig(
      supabaseUrl: configured ? 'https://example.supabase.co' : '',
      supabaseAnonKey: configured ? 'anon' : '',
      stripePublishableKey: configured ? 'pk_test' : '',
    ),
    auth: MemoryAuth(
      user:
          user ??
          const Profile(
            id: 'user-1',
            locale: 'en',
            displayName: 'Ada',
            email: 'ada@example.com',
          ),
    ),
    catalog:
        catalog ??
        MemoryCatalog(
          challenges: challenges ?? [open.challenge, story.challenge, draft],
          details: resolvedDetails,
          promos: promos ?? [samplePromo()],
        ),
    progress: progress ?? MemoryProgress(details: resolvedDetails),
    purchases: purchases ?? MemoryPurchases(),
    photos: MemoryPhotos(),
    photoCapture: MemoryCapture(),
    leaderboard: leaderboard,
    places: places,
    diplomas: diplomas,
    routing: routing,
    elevation: elevation,
    deviceLocation: deviceLocation,
  );
}

Widget wrapScreen(
  Widget child,
  AppServices services, {
  LocaleController? locale,
  LastOpenedChallengeStore? lastOpened,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => locale ?? LocaleController(initial: 'en'),
      ),
      ChangeNotifierProvider(
        create: (_) => lastOpened ?? LastOpenedChallengeStore(),
      ),
      Provider.value(value: services),
    ],
    child: MaterialApp(home: child),
  );
}

/// Icon-only bottom nav keeps the section name on the tooltip.
Finder bottomNavItem(String label) {
  return find.descendant(
    of: find.byKey(const Key('app-bottom-nav')),
    matching: find.byTooltip(label),
  );
}

Widget wrapApp(
  AppServices services, {
  LocaleController? locale,
  LastOpenedChallengeStore? lastOpened,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => locale ?? LocaleController(initial: 'en'),
      ),
      ChangeNotifierProvider(
        create: (_) => lastOpened ?? LastOpenedChallengeStore(),
      ),
      Provider.value(value: services),
    ],
    child: const ViateriaApp(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.implicitView!;
    view.physicalSize = const Size(390, 844);
    view.devicePixelRatio = 1.0;
  });

  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.implicitView!;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  testWidgets('signed-in shell shows four bottom destinations', (tester) async {
    await tester.pumpWidget(wrapApp(buildServices()));
    await tester.pumpAndSettle();

    final nav = find.byKey(const Key('app-bottom-nav'));
    expect(nav, findsOneWidget);
    expect(find.byKey(const Key('app-bottom-nav-shell')), findsOneWidget);

    final strings = AppStrings('en');
    expect(find.descendant(of: nav, matching: find.byType(Text)), findsNothing);
    expect(bottomNavItem(strings.catalogTitle), findsOneWidget);
    expect(bottomNavItem(strings.navLastChallenge), findsOneWidget);
    expect(bottomNavItem(strings.navMap), findsOneWidget);
    expect(bottomNavItem(strings.navProfile), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('app-bottom-nav')),
        matching: find.text(strings.navLeaderboard),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('app-bottom-nav')),
        matching: find.byIcon(Icons.military_tech_outlined),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('catalog-welcome-header')),
        matching: find.byIcon(Icons.military_tech_outlined),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.military_tech), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('app-bottom-nav')),
        matching: find.byIcon(Icons.person_outline),
      ),
      findsOneWidget,
    );

    final screenSize = tester.getSize(find.byType(Scaffold).first);
    final navTop = tester.getTopLeft(nav).dy;
    expect(navTop, greaterThan(screenSize.height / 2));
    await tester.scrollUntilVisible(
      find.text('Weekend hike'),
      300,
      scrollable: catalogVerticalScrollable(),
    );
    expect(find.text('Weekend hike'), findsOneWidget);

    final navRect = tester.getRect(nav);
    expect(navRect.left, AppShell.horizontalInset);
    expect(navRect.right, screenSize.width - AppShell.horizontalInset);
    expect(navRect.bottom, lessThan(screenSize.height));

    final shell = tester.widget<Material>(
      find.byKey(const Key('app-bottom-nav-shell')),
    );
    expect(shell.color, BrandColors.shellFill);
    expect(shell.elevation, 3);
    expect(shell.shadowColor, BrandColors.shellShadow);
    expect(shell.clipBehavior, Clip.antiAlias);
    expect(
      shell.shape,
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppShell.barRadius),
      ),
    );
    final shellRect = tester.getRect(
      find.byKey(const Key('app-bottom-nav-shell')),
    );
    expect(shellRect.left, AppShell.horizontalInset);
    expect(shellRect.right, screenSize.width - AppShell.horizontalInset);
    expect(shellRect.bottom, lessThan(screenSize.height));
  });

  testWidgets(
    'bottom nav floats above the home indicator without painting sage edge-to-edge',
    (tester) async {
      const homeIndicator = 34.0;
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = const FakeViewPadding(bottom: homeIndicator);
      tester.view.viewPadding = const FakeViewPadding(bottom: homeIndicator);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.view.resetPadding();
        tester.view.resetViewPadding();
      });

      await tester.pumpWidget(wrapApp(buildServices()));
      await tester.pumpAndSettle();

      final screenSize = tester.getSize(find.byType(Scaffold).first);
      final shellRect = tester.getRect(
        find.byKey(const Key('app-bottom-nav-shell')),
      );
      expect(shellRect.left, AppShell.horizontalInset);
      expect(shellRect.right, screenSize.width - AppShell.horizontalInset);
      expect(
        shellRect.bottom,
        lessThanOrEqualTo(
          screenSize.height - homeIndicator - AppShell.bottomInset + 0.5,
        ),
      );
      expect(shellRect.bottom, lessThan(screenSize.height - homeIndicator));
      expect(shellRect.top, greaterThan(screenSize.height / 2));

      final navRect = tester.getRect(find.byKey(const Key('app-bottom-nav')));
      expect(navRect.left, AppShell.horizontalInset);
      expect(navRect.right, screenSize.width - AppShell.horizontalInset);
      expect(
        navRect.bottom,
        lessThanOrEqualTo(
          screenSize.height - homeIndicator - AppShell.bottomInset + 0.5,
        ),
      );
    },
  );

  testWidgets('last-challenge tab shows empty state when none opened', (
    tester,
  ) async {
    final strings = AppStrings('en');
    await tester.pumpWidget(wrapApp(buildServices()));
    await tester.pumpAndSettle();

    await tester.tap(bottomNavItem(strings.navLastChallenge));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('last-challenge-empty')), findsOneWidget);
    expect(find.text(strings.lastChallengeEmpty), findsOneWidget);
    expect(find.text(strings.lastChallengeEmptyHint), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-nav')), findsOneWidget);
  });

  testWidgets('opening a catalog challenge updates last-opened tab', (
    tester,
  ) async {
    final strings = AppStrings('en');
    final store = LastOpenedChallengeStore();
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(wrapApp(buildServices(), lastOpened: store));
    await tester.pumpAndSettle();

    final card = find.byKey(const Key('catalog-hero-open-1'));
    await tester.scrollUntilVisible(
      card,
      300,
      scrollable: catalogVerticalScrollable(),
    );
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(store.challengeId, 'open-1');
    expect(find.text('Visit any stop'), findsWidgets);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byKey(const Key('challenge-back')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-nav')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(bottomNavItem(strings.navLastChallenge));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Open trail'), findsWidgets);
    expect(find.text('Visit any stop'), findsWidgets);
    expect(find.byKey(const Key('app-bottom-nav')), findsOneWidget);
  });

  testWidgets('map tab shows places search, filters and list toggle', (
    tester,
  ) async {
    final strings = AppStrings('en');
    await tester.pumpWidget(wrapApp(buildServices()));
    await tester.pumpAndSettle();

    await tester.tap(bottomNavItem(strings.navMap));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('map-empty')), findsNothing);
    expect(find.byKey(const Key('map-search-field')), findsOneWidget);
    expect(find.byKey(const Key('map-filter-button')), findsOneWidget);
    expect(find.byKey(const Key('map-view-toggle')), findsOneWidget);
    expect(find.byKey(const Key('map-poi-count')), findsOneWidget);
    expect(find.byKey(const Key('map-locate-fab')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-nav')), findsOneWidget);
  });

  testWidgets('profile tab opens profile with identity and sign out', (
    tester,
  ) async {
    final strings = AppStrings('en');
    await tester.pumpWidget(wrapApp(buildServices()));
    await tester.pumpAndSettle();

    expect(
      tester
          .getSize(find.byKey(const Key('catalog-welcome-avatar')))
          .shortestSide,
      greaterThanOrEqualTo(CatalogWelcomeHeader.avatarHitSize),
    );
    await tester.tap(find.byKey(const Key('catalog-welcome-avatar')));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-nav')), findsOneWidget);

    await tester.tap(bottomNavItem(strings.catalogTitle));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('catalog-welcome-header')), findsOneWidget);

    await tester.tap(bottomNavItem(strings.navProfile));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(ProfileScreen),
        matching: find.text('Ada'),
      ),
      findsOneWidget,
    );
    expect(find.text('ada@example.com'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(strings.signOut),
      200,
      scrollable: find.descendant(
        of: find.byType(ProfileScreen),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text(strings.signOut), findsOneWidget);
    expect(find.text(strings.language), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-nav')), findsOneWidget);
  });

  testWidgets(
    'catalog screen still lists published challenges without drafts',
    (tester) async {
      await tester.pumpWidget(
        wrapScreen(const CatalogScreen(), buildServices()),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('catalog-hero-open-1')),
        400,
        scrollable: catalogVerticalScrollable(),
      );
      expect(find.text('Open trail'), findsAtLeastNWidgets(1));
      await tester.scrollUntilVisible(
        find.text('Weekend hike'),
        400,
        scrollable: catalogVerticalScrollable(),
      );
      expect(find.text('Weekend hike'), findsOneWidget);
      expect(find.text('Hidden draft'), findsNothing);
    },
  );

  testWidgets('last challenge missing id is an empty state, not an error', (
    tester,
  ) async {
    final strings = AppStrings('en');
    await tester.pumpWidget(
      wrapScreen(
        const LastChallengeScreen(),
        buildServices(),
        lastOpened: LastOpenedChallengeStore(initialId: 'gone-1'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('last-challenge-missing')), findsOneWidget);
    expect(find.text(strings.lastChallengeMissing), findsOneWidget);
    expect(find.text(strings.errorGeneric), findsNothing);
  });

  testWidgets('last challenge keeps retry when a transient load fails', (
    tester,
  ) async {
    final strings = AppStrings('en');
    final open = sampleOpenChallenge();
    await tester.pumpWidget(
      wrapScreen(
        const LastChallengeScreen(),
        buildServices(
          progress: MemoryProgress(details: [open])
            ..fetchProgressError = Exception('timeout'),
        ),
        lastOpened: LastOpenedChallengeStore(initialId: open.challenge.id),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('last-challenge-missing')), findsNothing);
    expect(find.byKey(const Key('challenge-load-error')), findsOneWidget);
    expect(find.text(strings.errorGeneric), findsOneWidget);
    expect(find.text(strings.retry), findsOneWidget);
  });

  testWidgets('map tab still loads when challenge details fail', (
    tester,
  ) async {
    final strings = AppStrings('en');
    final open = sampleOpenChallenge();
    await tester.pumpWidget(
      wrapApp(
        buildServices(
          catalog: MemoryCatalog(challenges: [open.challenge], details: [open])
            ..fetchChallengeError = Exception('timeout'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(bottomNavItem(strings.navMap));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('map-load-error')), findsNothing);
    expect(find.byKey(const Key('map-search-field')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-nav')), findsOneWidget);
  });

  testWidgets(
    'bottom nav is shellFill with cream selected pill and forest unselected',
    (tester) async {
      await tester.pumpWidget(wrapApp(buildServices()));
      await tester.pumpAndSettle();

      final shell = tester.widget<Material>(
        find.byKey(const Key('app-bottom-nav-shell')),
      );
      expect(shell.color, BrandColors.shellFill);
      expect(BrandColors.shellFill, const Color(0xFF7D8B6A));
      expect(BrandColors.sage, const Color(0xFF9C9A7B));
      expect(shell.shadowColor, BrandColors.shellShadow);

      final pillSize = tester.getSize(
        find.byKey(const Key('sage-nav-indicator')),
      );
      expect(pillSize.width, AppShell.indicatorSize.width);
      expect(pillSize.height, AppShell.indicatorSize.height);

      final pill = tester.widget<Container>(
        find.byKey(const Key('sage-nav-indicator')),
      );
      final decoration = pill.decoration! as BoxDecoration;
      expect(decoration.color, AppShell.selectedPill);
      expect(
        decoration.borderRadius,
        BorderRadius.circular(AppShell.indicatorRadius),
      );

      expect(
        tester.widget<Icon>(find.byIcon(Icons.explore)).color,
        BrandColors.cream,
      );
      expect(tester.widget<Icon>(find.byIcon(Icons.explore)).size, 24);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.flag_outlined)).color,
        AppShell.unselectedForeground,
      );
      expect(
        tester.getSize(find.byKey(const Key('app-bottom-nav'))).height,
        AppShell.barHeight,
      );
      expect(AppShell.barHeight, 56);
    },
  );

  testWidgets('opening a challenge keeps the shell so tabs stay reachable', (
    tester,
  ) async {
    final strings = AppStrings('en');
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(wrapApp(buildServices()));
    await tester.pumpAndSettle();

    final card = find.byKey(const Key('catalog-hero-open-1'));
    await tester.scrollUntilVisible(
      card,
      300,
      scrollable: catalogVerticalScrollable(),
    );
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('challenge-title')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-nav')), findsOneWidget);
    expect(find.byType(AppShell), findsOneWidget);

    await tester.tap(bottomNavItem(strings.navMap));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('map-search-field')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-nav')), findsOneWidget);

    await tester.tap(bottomNavItem(strings.catalogTitle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('challenge-title')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-nav')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('catalog-results')), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byKey(const Key('app-bottom-nav')), findsOneWidget);
  });

  testWidgets('catalog welcome header greets the signed-in display name', (
    tester,
  ) async {
    final strings = AppStrings('en');
    await tester.pumpWidget(wrapApp(buildServices()));
    await tester.pumpAndSettle();

    final screenSize = tester.getSize(find.byType(Scaffold).first);
    expect(find.byKey(const Key('catalog-welcome-header')), findsOneWidget);
    expect(find.text(strings.welcomeBack), findsOneWidget);
    expect(find.byKey(const Key('catalog-welcome-name')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('catalog-welcome-name'))).data,
      'Ada',
    );
    expect(find.byType(Badge), findsNothing);
    expect(find.byKey(const Key('catalog-welcome-map')), findsNothing);
    expect(find.byKey(const Key('catalog-welcome-locale')), findsOneWidget);
    expect(
      find.byKey(const Key('catalog-welcome-leaderboard')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('catalog-welcome-profile')), findsNothing);
    expect(find.byKey(const Key('catalog-search-field')), findsOneWidget);
    expect(find.byKey(const Key('catalog-filter-chips')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('catalog-welcome-header')),
        matching: find.byKey(const Key('catalog-search-field')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('catalog-welcome-header')),
        matching: find.byKey(const Key('catalog-filter-chips')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('catalog-welcome-header')),
        matching: find.byKey(const Key('catalog-filter-country-chips')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('catalog-welcome-header')),
        matching: find.byKey(const Key('catalog-difficulty-chips')),
      ),
      findsOneWidget,
    );

    final header = tester.widget<Material>(
      find.byKey(const Key('catalog-welcome-header')),
    );
    expect(header.color, BrandColors.shellFill);
    expect(BrandColors.shellFill, const Color(0xFF7D8B6A));
    expect(BrandColors.sage, const Color(0xFF9C9A7B));
    expect(header.clipBehavior, Clip.antiAlias);
    expect(
      header.shape,
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CatalogWelcomeHeader.barRadius),
      ),
    );

    expect(
      tester.getSize(find.byKey(const Key('catalog-welcome-avatar'))),
      const Size(
        CatalogWelcomeHeader.avatarHitSize,
        CatalogWelcomeHeader.avatarHitSize,
      ),
    );
    expect(CatalogWelcomeHeader.avatarHitSize, greaterThanOrEqualTo(44));
    expect(
      tester.getSize(find.byKey(const Key('catalog-welcome-locale'))),
      const Size(
        CatalogWelcomeHeader.actionSize,
        CatalogWelcomeHeader.actionSize,
      ),
    );
    expect(
      tester.getSize(find.byKey(const Key('catalog-welcome-leaderboard'))),
      tester.getSize(find.byKey(const Key('catalog-welcome-locale'))),
    );

    final greeting = tester.widget<Text>(
      find.byKey(const Key('catalog-welcome-greeting')),
    );
    expect(greeting.style?.color, BrandColors.cream);
    final name = tester.widget<Text>(
      find.byKey(const Key('catalog-welcome-name')),
    );
    expect(name.style?.color, BrandColors.cream);
    expect(name.style?.fontWeight, FontWeight.w700);

    final localeButton = tester.widget<IconButton>(
      find.descendant(
        of: find.byKey(const Key('catalog-welcome-locale')),
        matching: find.byType(IconButton),
      ),
    );
    expect(
      localeButton.style?.backgroundColor?.resolve({}),
      BrandColors.creamPill,
    );
    expect(localeButton.style?.foregroundColor?.resolve({}), BrandColors.cream);
    final leaderboardButton = tester.widget<IconButton>(
      find.descendant(
        of: find.byKey(const Key('catalog-welcome-leaderboard')),
        matching: find.byType(IconButton),
      ),
    );
    expect(
      leaderboardButton.style?.backgroundColor?.resolve({}),
      BrandColors.creamPill,
    );
    expect(
      leaderboardButton.style?.foregroundColor?.resolve({}),
      BrandColors.cream,
    );
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byKey(const Key('catalog-welcome-leaderboard')),
              matching: find.byIcon(Icons.military_tech_outlined),
            ),
          )
          .color,
      BrandColors.cream,
    );

    expect(
      tester
          .widget<Text>(find.byKey(const Key('catalog-welcome-locale-label')))
          .data,
      'EN',
    );

    final headerRect = tester.getRect(
      find.byKey(const Key('catalog-welcome-header')),
    );
    expect(headerRect.left, CatalogWelcomeHeader.horizontalInset);
    expect(
      headerRect.right,
      screenSize.width - CatalogWelcomeHeader.horizontalInset,
    );
    expect(headerRect.top, CatalogWelcomeHeader.topGap);

    final searchRect = tester.getRect(
      find.byKey(const Key('catalog-search-field')),
    );
    final chipsRect = tester.getRect(
      find.byKey(const Key('catalog-filter-chips')),
    );
    final greetingBottom = tester
        .getBottomLeft(find.byKey(const Key('catalog-welcome-greeting')))
        .dy;
    expect(searchRect.top, greaterThan(greetingBottom));
    expect(searchRect.bottom, lessThan(headerRect.bottom));
    expect(chipsRect.top, greaterThan(searchRect.bottom));
    expect(chipsRect.bottom, lessThanOrEqualTo(headerRect.bottom + 0.5));
    expect(chipsRect.height, closeTo(CatalogFilterChipRow.areaHeight, 0.5));
    final difficultyRect = tester.getRect(
      find.byKey(const Key('catalog-difficulty-chips')),
    );
    final accessRect = tester.getRect(
      find.byKey(const Key('catalog-filter-mode-open')),
    );
    final countryRect = tester.getRect(
      find.byKey(const Key('catalog-filter-country-chips')),
    );
    expect(
      (difficultyRect.center.dy - accessRect.center.dy).abs(),
      lessThan(1.5),
    );
    expect(countryRect.top, greaterThan(difficultyRect.bottom - 0.5));
    expect(countryRect.height, closeTo(CatalogFilterChip.height, 0.5));
    expect(
      headerRect.height,
      lessThanOrEqualTo(
        CatalogWelcomeHeader.typicalPhoneViewportHeight *
            CatalogWelcomeHeader.maxViewportFraction,
      ),
    );
    expect(
      searchRect.left,
      headerRect.left + CatalogWelcomeHeader.innerHorizontalPadding,
    );
    expect(
      chipsRect.left,
      headerRect.left + CatalogWelcomeHeader.innerHorizontalPadding,
    );
    expect(
      searchRect.right,
      headerRect.right - CatalogWelcomeHeader.innerHorizontalPadding,
    );
    final searchField = tester.widget<TextField>(
      find.byKey(const Key('catalog-search-field')),
    );
    expect(searchField.decoration?.fillColor, BrandColors.creamFill);
    expect(searchField.style?.color, BrandColors.forest);
    expect(
      (searchField.decoration?.prefixIcon as Icon?)?.color,
      BrandColors.forest,
    );
  });

  testWidgets(
    'catalog welcome header falls back when display name is missing',
    (tester) async {
      await tester.pumpWidget(
        wrapApp(
          buildServices(
            user: const Profile(
              id: 'user-1',
              locale: 'en',
              email: 'ada@example.com',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('catalog-welcome-name'))).data,
        AppStrings('en').welcomeNameFallback,
      );
    },
  );

  testWidgets('catalog welcome header copy is Czech by locale', (tester) async {
    await tester.pumpWidget(
      wrapApp(buildServices(), locale: LocaleController(initial: 'cs')),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings('cs').welcomeBack), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('catalog-welcome-name'))).data,
      'Ada',
    );
  });

  testWidgets(
    'catalog welcome header stays cream in the status bar and inset below it',
    (tester) async {
      const statusBar = 47.0;
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = const FakeViewPadding(top: statusBar);
      tester.view.viewPadding = const FakeViewPadding(top: statusBar);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.view.resetPadding();
        tester.view.resetViewPadding();
      });

      await tester.pumpWidget(wrapApp(buildServices()));
      await tester.pumpAndSettle();

      final screenSize = tester.getSize(find.byType(Scaffold).first);
      final headerRect = tester.getRect(
        find.byKey(const Key('catalog-welcome-header')),
      );
      expect(headerRect.left, CatalogWelcomeHeader.horizontalInset);
      expect(
        headerRect.right,
        screenSize.width - CatalogWelcomeHeader.horizontalInset,
      );
      expect(headerRect.top, statusBar + CatalogWelcomeHeader.topGap);
      expect(headerRect.top, greaterThan(statusBar));
      expect(
        Theme.of(
          tester.element(find.byKey(const Key('catalog-welcome-header'))),
        ).scaffoldBackgroundColor,
        BrandColors.cream,
      );
    },
  );

  testWidgets('catalog welcome locale menu switches CS / EN / DE', (
    tester,
  ) async {
    final locale = LocaleController(initial: 'en');
    await tester.pumpWidget(wrapApp(buildServices(), locale: locale));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('catalog-welcome-map')), findsNothing);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('catalog-welcome-locale-label')))
          .data,
      'EN',
    );
    expect(find.text(AppStrings('en').welcomeBack), findsOneWidget);

    await tester.tap(find.byKey(const Key('catalog-welcome-locale')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('catalog-welcome-locale-cs')), findsOneWidget);
    expect(find.byKey(const Key('catalog-welcome-locale-en')), findsOneWidget);
    expect(find.byKey(const Key('catalog-welcome-locale-de')), findsOneWidget);

    await tester.tap(find.byKey(const Key('catalog-welcome-locale-cs')));
    await tester.pumpAndSettle();

    expect(locale.locale, 'cs');
    expect(find.text(AppStrings('cs').welcomeBack), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('catalog-welcome-locale-label')))
          .data,
      'CS',
    );

    await tester.tap(find.byKey(const Key('catalog-welcome-locale')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('catalog-welcome-locale-de')));
    await tester.pumpAndSettle();
    expect(locale.locale, 'de');
    expect(find.text(AppStrings('de').welcomeBack), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('catalog-welcome-locale-label')))
          .data,
      'DE',
    );
  });

  testWidgets('header medal opens the leaderboard and keeps the shell', (
    tester,
  ) async {
    final strings = AppStrings('en');
    await tester.pumpWidget(wrapApp(buildServices()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('catalog-welcome-map')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('catalog-welcome-header')),
        matching: find.byIcon(Icons.person_outline),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('catalog-welcome-leaderboard')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('leaderboard-title')), findsOneWidget);
    expect(find.text(strings.leaderboardTitle), findsOneWidget);
    expect(find.byKey(const Key('catalog-welcome-header')), findsOneWidget);
    expect(find.byKey(const Key('leaderboard-sheet')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-nav')), findsOneWidget);
    expect(find.byType(Badge), findsNothing);
    expect(bottomNavItem(strings.navProfile), findsOneWidget);
  });

  testWidgets(
    'bottom nav is icon-only with a centered pill and 48 dp targets',
    (tester) async {
      final locale = LocaleController(initial: 'en');
      await tester.pumpWidget(wrapApp(buildServices(), locale: locale));
      await tester.pumpAndSettle();

      Future<void> expectLocalized(String code) async {
        final strings = AppStrings(code);
        final nav = find.byKey(const Key('app-bottom-nav'));
        expect(
          find.descendant(of: nav, matching: find.byType(Text)),
          findsNothing,
        );
        void expectDestinationIcon(IconData selected, IconData unselected) {
          expect(
            find.descendant(
              of: nav,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Icon &&
                    (widget.icon == selected || widget.icon == unselected),
              ),
            ),
            findsOneWidget,
          );
        }

        expectDestinationIcon(Icons.explore, Icons.explore_outlined);
        expectDestinationIcon(Icons.flag, Icons.flag_outlined);
        expectDestinationIcon(Icons.map, Icons.map_outlined);
        expect(
          find.descendant(of: nav, matching: find.byIcon(Icons.person_outline)),
          findsOneWidget,
        );
        final labels = [
          strings.catalogTitle,
          strings.navLastChallenge,
          strings.navMap,
          strings.navProfile,
        ];
        expect(
          tester
              .widgetList<Tooltip>(
                find.descendant(of: nav, matching: find.byType(Tooltip)),
              )
              .map((tooltip) => tooltip.message)
              .toList(),
          labels,
        );
        final hits = find.descendant(
          of: nav,
          matching: find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.properties.button == true,
          ),
        );
        expect(hits, findsNWidgets(4));
        for (final label in labels) {
          expect(bottomNavItem(label), findsOneWidget);
          expect(
            find.descendant(of: nav, matching: find.bySemanticsLabel(label)),
            findsOneWidget,
          );
        }
        for (final element in hits.evaluate()) {
          final size = tester.getSize(find.byWidget(element.widget));
          expect(size.width, greaterThanOrEqualTo(48));
          expect(size.height, greaterThanOrEqualTo(48));
        }
        final navRect = tester.getRect(nav);
        final pillRect = tester.getRect(
          find.byKey(const Key('nav-pill-motion')),
        );
        expect(pillRect.width, AppShell.indicatorSize.width);
        expect(pillRect.height, AppShell.indicatorSize.height);
        expect(
          pillRect.top,
          closeTo(
            navRect.top +
                (AppShell.barHeight - AppShell.indicatorSize.height) / 2,
            0.5,
          ),
        );
        expect(pillRect.center.dy, closeTo(navRect.center.dy, 0.5));
        final icons = find.descendant(of: nav, matching: find.byType(Icon));
        expect(icons, findsNWidgets(4));
        for (final element in icons.evaluate()) {
          final icon = tester.widget<Icon>(find.byWidget(element.widget));
          expect(icon.size, 24);
          expect(
            tester.getRect(find.byWidget(element.widget)).center.dy,
            closeTo(navRect.center.dy, 0.5),
          );
        }
      }

      await expectLocalized('en');
      final start = tester
          .getTopLeft(find.byKey(const Key('sage-nav-indicator')))
          .dx;
      await tester.tap(bottomNavItem(AppStrings('en').navMap));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      final mid = tester
          .getTopLeft(find.byKey(const Key('sage-nav-indicator')))
          .dx;
      await tester.pumpAndSettle();
      final end = tester
          .getTopLeft(find.byKey(const Key('sage-nav-indicator')))
          .dx;
      expect(end, greaterThan(start + 20));
      expect(mid, greaterThan(start + 4));
      expect(mid, lessThan(end - 4));
      final navRect = tester.getRect(find.byKey(const Key('app-bottom-nav')));
      final pillRect = tester.getRect(find.byKey(const Key('nav-pill-motion')));
      expect(pillRect.center.dy, closeTo(navRect.center.dy, 0.5));

      await locale.setLocale('cs');
      await tester.pumpAndSettle();
      await expectLocalized('cs');
      await locale.setLocale('de');
      await tester.pumpAndSettle();
      await expectLocalized('de');
    },
  );

  testWidgets('expanded width uses a labeled navigation rail', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrapApp(buildServices()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('app-nav-rail')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-nav')), findsNothing);
    final rail = tester.widget<NavigationRail>(
      find.byKey(const Key('app-nav-rail')),
    );
    expect(rail.backgroundColor, BrandColors.shellFill);
    expect(rail.labelType, NavigationRailLabelType.all);
    expect(find.text(AppStrings('en').navMap), findsOneWidget);
  });
}
