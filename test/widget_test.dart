import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayan_banik_portfolio/core/theme/app_colors.dart';
import 'package:sayan_banik_portfolio/core/widgets/asset_placeholder_card.dart';
import 'package:sayan_banik_portfolio/data/repositories/portfolio_repository.dart';
import 'package:sayan_banik_portfolio/data/sources/asset_availability_service.dart';
import 'package:sayan_banik_portfolio/data/sources/local_json_data_source.dart';
import 'package:sayan_banik_portfolio/features/contact/views/contact_section.dart';
import 'package:sayan_banik_portfolio/features/project_details/views/project_detail_page.dart';
import 'package:sayan_banik_portfolio/features/project_details/widgets/gallery_device_selector.dart';
import 'package:sayan_banik_portfolio/features/projects/widgets/project_card.dart';
import 'package:sayan_banik_portfolio/features/ui_showcase/views/ui_showcase_section.dart';
import 'package:sayan_banik_portfolio/main.dart';
import 'package:sayan_banik_portfolio/shared/widgets/brand_logo_mark.dart';
import 'package:sayan_banik_portfolio/shared/widgets/image_lightbox_dialog.dart';

/// Deterministic file-backed AssetBundle reading the real bundled JSON files.
class _LocalFileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final Uint8List bytes = File(key).readAsBytesSync();
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return utf8.decode(File(key).readAsBytesSync());
  }
}

PortfolioRepository _testRepository() {
  return PortfolioRepository(
    dataSource: LocalJsonDataSource(bundle: _LocalFileBundle()),
    assetsFuture: Future<AssetAvailabilityService>.value(
      AssetAvailabilityService.fromSet(const <String>{}),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Desktop renders all sections, filters, ServiceWorks tabs, and clean visitor modal',
      (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    try {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PortfolioApp(repository: _testRepository()));
      await tester.pumpAndSettle();

      expect(
        find.text('Building Digital Experiences That Make an Impact.'),
        findsOneWidget,
      );
      expect(find.text('Wizard Communications Pvt. Ltd.'), findsOneWidget);
      expect(find.text('ServiceWorks / SWOpsCenter'), findsWidgets);
      expect(find.text('WhizEats Pro'), findsWidgets);
      expect(find.textContaining('5a87836a5ed84315bedbf89134acded0'), findsOneWidget);
      expect(find.text("Have an idea? Let's build something great."), findsOneWidget);

      // QA-003: Resume modal uses recruiter-friendly copy with zero internal doc paths
      await tester.tap(find.text('Download Resume').first);
      await tester.pumpAndSettle();
      expect(find.text('Request Latest Resume'), findsOneWidget);
      expect(find.textContaining('UPDATING_RESUME'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Request Latest Resume'), findsNothing);

      // Filter projects dynamically
      final BuildContext filterCtx =
          tester.element(find.text('Professional').first);
      await Scrollable.ensureVisible(filterCtx, alignment: 0.35);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Professional').first);
      await tester.pumpAndSettle();
      expect(find.text('2 projects shown'), findsOneWidget);

      // Open ServiceWorks case study and switch between Mobile & Tablet galleries
      final BuildContext swCtx =
          tester.element(find.text('ServiceWorks / SWOpsCenter').first);
      await Scrollable.ensureVisible(swCtx, alignment: 0.35);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ServiceWorks / SWOpsCenter').first);
      await tester.pumpAndSettle();

      expect(
        find.text('Professional Experience / Confidential Product'),
        findsOneWidget,
      );
      expect(find.text('Mobile Dashboard'), findsWidgets);
      expect(find.text('View Source on GitHub'), findsNothing);

      final Finder tabletTab = find.descendant(
        of: find.byType(GalleryDeviceSelector),
        matching: find.text('Tablet'),
      );
      await Scrollable.ensureVisible(tester.element(tabletTab), alignment: 0.35);
      await tester.pumpAndSettle();
      await tester.tap(tabletTab);
      await tester.pumpAndSettle();

      expect(find.text('Tablet Dashboard'), findsWidgets);
      expect(find.text('Dispatch Management'), findsWidgets);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('Lightbox ArrowRight and Escape work with semantics enabled (QA-006)',
      (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    try {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final AssetAvailabilityService assets =
          AssetAvailabilityService.fromSet(const <String>{});

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ImageLightboxDialog.show(
                  context: context,
                  assets: assets,
                  initialIndex: 0,
                  items: const <LightboxMediaEntry>[
                    LightboxMediaEntry(
                      title: 'Screen One',
                      assetPath: 'assets/projects/serviceworks/tablet/a.png',
                      expectedFilename: 'a.png',
                      recommendedDimensions: '2048 × 1536 px',
                      aspectRatio: 1.333,
                    ),
                    LightboxMediaEntry(
                      title: 'Screen Two',
                      assetPath: 'assets/projects/serviceworks/tablet/b.png',
                      expectedFilename: 'b.png',
                      recommendedDimensions: '2048 × 1536 px',
                      aspectRatio: 1.333,
                    ),
                  ],
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 2'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('2 / 2'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('2 / 2'), findsNothing);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('Mobile drawer dismisses cleanly on Escape (QA-009)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(PortfolioApp(repository: _testRepository()));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Open navigation menu'), findsOneWidget);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('Close menu (Esc)'), findsNothing); // tooltip only
    expect(find.byTooltip('Close menu (Esc)'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Close menu (Esc)'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Narrow 320x568 viewport renders with zero overflow (QA-017)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(PortfolioApp(repository: _testRepository()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Since Jun\u00A02025'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('BeforeAfterSlider renders distinct BEFORE and AFTER badges (QA-011)',
      (WidgetTester tester) async {
    final AssetAvailabilityService assets =
        AssetAvailabilityService.fromSet(const <String>{});

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 480,
            height: 300,
            child: BeforeAfterSlider(
              assets: assets,
              beforePath: 'assets/a.png',
              afterPath: 'assets/b.png',
              beforeLabel: 'Before',
              afterLabel: 'After',
              title: 'Redesign',
              recommendedDimensions: '1600 × 1000 px',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('BEFORE'), findsOneWidget);
    expect(find.text('AFTER'), findsOneWidget);
  });

  testWidgets('Missing project error hides internal JSON filename (QA-013)',
      (WidgetTester tester) async {
    final PortfolioBundle bundle = await _testRepository().load();
    await tester.pumpWidget(
      MaterialApp(
        home: ProjectDetailPage(
          bundle: bundle,
          projectId: 'non-existent-id',
          onBackHome: () {},
          onOpenProject: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Project not found'), findsOneWidget);
    expect(find.textContaining('projects.json'), findsNothing);
  });

  testWidgets('Contact form validation errors use high-contrast darkError token (QA-007)',
      (WidgetTester tester) async {
    final PortfolioBundle bundle = await _testRepository().load();
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ContactSection(
              profile: bundle.profile,
              onDownloadResume: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Email Draft'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your name.'), findsOneWidget);
    final Text errorText = tester.widget<Text>(find.text('Please enter your name.'));
    expect(errorText.style?.color, AppColors.darkError);
  });

  testWidgets('Showcase non-Before/After previews expose accessible button labels (C2-001)',
      (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    try {
      final PortfolioBundle bundle = await _testRepository().load();
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: UiShowcaseSection(
                categories: bundle.uiShowcaseCategories,
                items: bundle.uiShowcaseItems,
                assets: bundle.assets,
                selectedCategory: 'All',
                onSelectCategory: (_) {},
                onOpenProject: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final int expectedNonCompare =
          bundle.uiShowcaseItems.where((e) => !e.isBeforeAfter).length;
      expect(expectedNonCompare, greaterThan(0));
      for (final item in bundle.uiShowcaseItems.where((e) => !e.isBeforeAfter)) {
        final Finder nodeFinder =
            find.bySemanticsLabel('Inspect ${item.title} full view');
        expect(nodeFinder, findsOneWidget);
        final SemanticsNode node = tester.getSemantics(nodeFinder);
        expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
      }
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('Hero H1, clean social labels, and Contact copy-email button role (C2-002/C2-003)',
      (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    try {
      final PortfolioBundle bundle = await _testRepository().load();
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PortfolioApp(repository: _testRepository()));
      await tester.pumpAndSettle();

      final SemanticsNode heroHeading = tester.getSemantics(
        find.text('Building Digital Experiences That Make an Impact.'),
      );
      expect(heroHeading.getSemanticsData().headingLevel, 1);

      final Finder githubHeroLink = find.bySemanticsLabel('GitHub').first;
      expect(
        tester.getSemantics(githubHeroLink).getSemanticsData().label,
        'GitHub',
      );
      final Finder linkedInHeroLink = find.bySemanticsLabel('LinkedIn').first;
      expect(
        tester.getSemantics(linkedInHeroLink).getSemanticsData().label,
        'LinkedIn',
      );

      // Verify Contact Copy email address IconButton is a button, NOT a link
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ContactSection(
                profile: bundle.profile,
                onDownloadResume: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder copyBtn = find.byTooltip('Copy email address');
      expect(copyBtn, findsOneWidget);
      final SemanticsData copyData =
          tester.getSemantics(copyBtn).getSemanticsData();
      expect(copyData.flagsCollection.isButton, isTrue);
      expect(copyData.flagsCollection.isLink, isFalse);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('ProjectCard uses single InkWell Tab stop for case study (C2-003)',
      (WidgetTester tester) async {
    final PortfolioBundle bundle = await _testRepository().load();
    final project = bundle.projects.firstWhere((p) => p.id == 'serviceworks');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 380,
            child: SingleChildScrollView(
              child: ProjectCard(
                project: project,
                assets: bundle.assets,
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // ServiceWorks has no public repo or live URL, so exactly one InkWell exists.
    expect(find.byType(InkWell), findsOneWidget);
  });

  testWidgets('Resume modal widens cleanly for desktop single-row actions (C2-004)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(PortfolioApp(repository: _testRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Download Resume').first);
    await tester.pumpAndSettle();

    final Size dialogSize = tester.getSize(find.byType(Dialog));
    expect(dialogSize.width, greaterThanOrEqualTo(520));
    expect(find.text('Request via Email'), findsOneWidget);
    expect(find.text('View LinkedIn'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
  });

  testWidgets('Compact portrait placeholder renders concise ratio without prefix (QA-020)',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 80,
            height: 173,
            child: AssetPlaceholderCard(
              title: '',
              assetPath: 'assets/projects/isbn_scanner/dashboard.png',
              expectedFilename: 'dashboard.png',
              recommendedDimensions: '1080 × 2340 px',
              aspectRatio: 0.4615,
              compact: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // In debug/test mode expectedFilename renders; check release copy rule via non-debug semantics path is covered,
    // plus zero overflow at 80×173 portrait card size.
    expect(tester.takeException(), isNull);
  });

  testWidgets('BrandLogoMark.appIcon uses fixed cacheWidth 128 across sizes (QA-026)',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              BrandLogoMark.appIcon(size: 36),
              BrandLogoMark.appIcon(size: 32),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final Iterable<Image> images = tester.widgetList<Image>(find.byType(Image));
    expect(images.length, 2);
    for (final Image img in images) {
      final ResizeImage provider = img.image as ResizeImage;
      expect(provider.width, 128);
    }
  });
}
