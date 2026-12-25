import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viateria/data/app_services.dart';
import 'package:viateria/data/last_opened_challenge.dart';
import 'package:viateria/l10n/app_strings.dart';
import 'package:viateria/l10n/locale_controller.dart';
import 'package:viateria/map/place_catalog.dart';
import 'package:viateria/models/models.dart';
import 'package:viateria/theme/app_theme.dart';
import 'package:viateria/ui/screens/challenge_screen.dart';

import 'auth_register_form_test.dart';
import 'bottom_nav_test.dart';
import 'helpers/fakes.dart';
import 'helpers/map_harness.dart';

/// Frames for the 60–30–10 visual check.
///
/// `CAPTURE_SCHEME=1 flutter test test/color_scheme_shots_test.dart`
void main() {
  if (Platform.environment['CAPTURE_SCHEME'] != '1') return;

  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    debugDisableShadows = false;
  });

  tearDown(() {
    debugDisableShadows = true;
  });

  testWidgets('60-30-10 frames at 390 and 1280', (tester) async {
    await tester.runAsync(_loadFonts);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final open = sampleOpenChallenge(
      coverImageUrl: 'asset://assets/challenges/alice-manfield.jpg',
    );
    final storySource = sampleStoryChallenge(
      coverImageUrl: 'asset://assets/challenges/beskydy-autumn.jpg',
    );
    final storyChallenge = _withCopy(
      storySource.challenge,
      const [
        LocalizedText(
          locale: 'cs',
          title: 'Podzim v Beskydech',
          description: 'Odemykejte zastávky postupně.',
        ),
        LocalizedText(
          locale: 'en',
          title: 'Autumn in the Beskids',
          description: 'Unlock each stop in order.',
        ),
      ],
    );
    final story = ChallengeDetail(
      challenge: storyChallenge,
      waypoints: storySource.waypoints,
    );
    final services = buildServices(
      challenges: [open.challenge, storyChallenge],
      details: [open, story],
      places: MemoryPlaceCatalog(samplePlaces()),
    );

    Future<void> shot(String name) async {
      await tester.pump();
      goldenFileComparator = _ArtifactGolden();
      await expectLater(
        find.byType(MaterialApp).first,
        matchesGoldenFile(name),
      );
    }

    /// Cover underlays keep a repeating skeleton, so [pumpAndSettle] never
    /// returns once a photo is on screen. Pump the future and one image frame.
    Future<void> pumpReady() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> resetTree() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    void useView(Size size) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
    }

    for (final frame in const [
      (name: 'scheme-login-390.png', size: Size(390, 844)),
      (name: 'scheme-login-1280.png', size: Size(1280, 800)),
    ]) {
      useView(frame.size);
      await resetTree();
      await tester.pumpWidget(wrapAuth());
      await tester.pumpAndSettle();
      await shot(frame.name);
    }

    for (final frame in const [
      (name: 'scheme-catalog-390.png', size: Size(390, 844)),
      (name: 'scheme-catalog-1280.png', size: Size(1280, 900)),
    ]) {
      useView(frame.size);
      await resetTree();
      await tester.pumpWidget(
        wrapApp(services, locale: LocaleController(initial: 'cs')),
      );
      await pumpReady();
      expect(find.byKey(const Key('catalog-hero-carousel')), findsOneWidget);
      await shot(frame.name);
    }

    final strings = AppStrings('cs');
    for (final frame in const [
      (name: 'scheme-profile-390.png', size: Size(390, 844)),
      (name: 'scheme-profile-1280.png', size: Size(1280, 900)),
    ]) {
      useView(frame.size);
      await resetTree();
      await tester.pumpWidget(
        wrapApp(services, locale: LocaleController(initial: 'cs')),
      );
      await pumpReady();
      await tester.tap(find.text(strings.navProfile).last);
      await pumpReady();
      expect(find.byKey(const Key('profile-visited-city')), findsOneWidget);
      await shot(frame.name);
    }

    for (final frame in const [
      (name: 'scheme-challenge-390.png', size: Size(390, 1300)),
      (name: 'scheme-challenge-1280.png', size: Size(1280, 900)),
    ]) {
      useView(frame.size);
      await resetTree();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => LocaleController(initial: 'cs'),
            ),
            ChangeNotifierProvider(
              create: (_) => LastOpenedChallengeStore(initialId: 'story-1'),
            ),
            Provider.value(value: services),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            home: const ChallengeScreen(challengeId: 'story-1'),
          ),
        ),
      );
      await pumpReady();
      expect(find.text('Podzim v Beskydech'), findsWidgets);
      final cta = find.byKey(const Key('challenge-floating-pay-medal'));
      final sticky = find.byKey(const Key('challenge-sticky-pay-medal'));
      expect(
        cta.evaluate().isNotEmpty || sticky.evaluate().isNotEmpty,
        isTrue,
      );
      await shot(frame.name);
    }
    debugDisableShadows = true;
  });
}

Challenge _withCopy(Challenge source, List<LocalizedText> translations) {
  return Challenge(
    id: source.id,
    slug: source.slug,
    accessMode: source.accessMode,
    pricingType: source.pricingType,
    priceCents: source.priceCents,
    diplomaPriceCents: source.diplomaPriceCents,
    medalPriceCents: source.medalPriceCents,
    currency: source.currency,
    status: source.status,
    countryCode: source.countryCode,
    region: 'Beskydy',
    coverImageUrl: source.coverImageUrl,
    fapiFormUrlDiploma: source.fapiFormUrlDiploma,
    fapiFormUrlMedal: source.fapiFormUrlMedal,
    difficulty: CatalogDifficulty.normal,
    length: ChallengeLength.medium,
    translations: translations,
  );
}

Future<void> _loadFonts() async {
  await _loadFamily('Roboto', const [
    '/usr/share/fonts/truetype/macos/Inter-Regular.ttf',
    '/usr/share/fonts/truetype/macos/Inter-Medium.ttf',
    '/usr/share/fonts/truetype/macos/Inter-SemiBold.ttf',
    '/usr/share/fonts/truetype/macos/Inter-Bold.ttf',
  ]);
  await _loadFamily('Onest', const [
    'assets/fonts/Onest[wght].ttf',
  ], fromBundle: true);
  await _loadFamily('MaterialIcons', const [
    '/home/ubuntu/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
  for (final asset in const [
    'assets/challenges/beskydy-autumn.jpg',
    'assets/challenges/alice-manfield.jpg',
  ]) {
    final done = Completer<void>();
    final stream = AssetImage(asset).resolve(
      ImageConfiguration(bundle: rootBundle, devicePixelRatio: 1),
    );
    late ImageStreamListener listener;
    listener = ImageStreamListener(
      (_, _) {
        stream.removeListener(listener);
        if (!done.isCompleted) done.complete();
      },
      onError: (error, stack) {
        stream.removeListener(listener);
        if (!done.isCompleted) done.completeError(error, stack);
      },
    );
    stream.addListener(listener);
    await done.future;
  }
}

Future<void> _loadFamily(
  String family,
  List<String> paths, {
  bool fromBundle = false,
}) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final Future<ByteData> data = fromBundle
        ? rootBundle.load(path)
        : _fileBytes(path);
    loader.addFont(data);
  }
  await loader.load();
}

Future<ByteData> _fileBytes(String path) async {
  final bytes = await File(path).readAsBytes();
  return ByteData.sublistView(Uint8List.fromList(bytes));
}

class _ArtifactGolden extends GoldenFileComparator {
  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final name = golden.pathSegments.isEmpty
        ? golden.toString()
        : golden.pathSegments.last;
    final file = File('/opt/cursor/artifacts/$name');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(imageBytes, flush: true);
    return true;
  }

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) {
    return compare(imageBytes, golden);
  }
}
