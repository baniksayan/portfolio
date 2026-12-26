import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayan_banik_portfolio/data/repositories/portfolio_repository.dart';
import 'package:sayan_banik_portfolio/data/sources/asset_availability_service.dart';
import 'package:sayan_banik_portfolio/data/sources/local_json_data_source.dart';
import 'package:sayan_banik_portfolio/features/project_details/widgets/gallery_device_selector.dart';
import 'package:sayan_banik_portfolio/main.dart';

/// Deterministic file-backed AssetBundle for widget tests (reads real JSON files).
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

  testWidgets('Desktop viewport renders all sections and opens ServiceWorks detail page',
      (WidgetTester tester) async {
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

    // Filter projects dynamically (scrolled below sticky 72px navbar)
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
  });

  testWidgets('Mobile viewport renders cleanly without overflow errors',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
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
    expect(find.byTooltip('Open navigation menu'), findsOneWidget);

    // Open animated mobile navigation drawer
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('UI/UX Showcase'), findsWidgets);
    expect(find.text('Download Resume'), findsWidgets);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Tablet portrait viewport renders cleanly without overflow errors',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(768, 1024);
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
    expect(tester.takeException(), isNull);
  });
}
