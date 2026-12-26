import 'package:flutter_test/flutter_test.dart';
import 'package:sayan_banik_portfolio/core/widgets/equal_height_grid.dart';
import 'package:sayan_banik_portfolio/data/models/project.dart';
import 'package:sayan_banik_portfolio/data/repositories/portfolio_repository.dart';
import 'package:sayan_banik_portfolio/data/sources/asset_availability_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads all bundled JSON files and respects confidentiality & links', () async {
    final PortfolioRepository repo = PortfolioRepository(
      assetsFuture: Future<AssetAvailabilityService>.value(
        AssetAvailabilityService.fromSet(const <String>{}),
      ),
    );
    final PortfolioBundle bundle = await repo.load();

    expect(bundle.profile.fullName, 'Sayan Banik');
    expect(bundle.profile.email, 'sayanbanikcob@gmail.com');
    expect(bundle.experience.first.company, 'Wizard Communications Pvt. Ltd.');
    expect(bundle.experience.first.responsibilities.length, 9);

    // Confidential company projects must not expose public repo or companion URLs
    final Project? serviceWorks = bundle.findProjectById('serviceworks');
    expect(serviceWorks, isNotNull);
    expect(serviceWorks!.isConfidential, isTrue);
    expect(serviceWorks.publicRepositoryUrl, isNull);
    expect(serviceWorks.publicCompanionRepositories, isEmpty);
    expect(
      serviceWorks.galleryGroups.map((g) => g.id).toList(),
      equals(<String>['mobile', 'tablet']),
    );

    final Project? whizEats = bundle.findProjectById('whizeats-pro');
    expect(whizEats, isNotNull);
    expect(whizEats!.isConfidential, isTrue);
    expect(whizEats.publicRepositoryUrl, isNull);
    expect(
      whizEats.galleryGroups.map((g) => g.id).toList(),
      equals(<String>['pos-tablet', 'kds']),
    );

    // QA-022: Paper Pen live URL & ISBN companion BookFair-Manager repo
    final Project? paperPen = bundle.findProjectById('paper-pen');
    expect(
      paperPen?.validLiveUrl,
      'https://baniksayan.github.io/Paper-Pen-Publishing-House/',
    );
    final Project? isbn = bundle.findProjectById('isbn-scanner');
    expect(isbn?.publicCompanionRepositories.length, 1);
    expect(
      isbn?.publicCompanionRepositories.first.url,
      'https://github.com/baniksayan/BookFair-Manager',
    );

    // QA-025: Single-year project date range avoids redundant "2025 – 2025"
    final Project? smartSplit = bundle.findProjectById('smartsplit');
    expect(smartSplit?.dateRangeLabel, '2025');

    // GitHub showcase excludes confidential company repos
    final Iterable<String> repoNames =
        bundle.githubRepos.map((r) => r.name.toLowerCase());
    expect(repoNames.contains('restaurant_pos_system'), isFalse);
    expect(repoNames.contains('serviceworks'), isFalse);

    // Certifications match verified credentials with no fabricated URLs
    final ibm = bundle.certifications.firstWhere((c) => c.id == 'ibm-html');
    expect(ibm.credentialId, '5a87836a5ed84315bedbf89134acded0');
    expect(ibm.validCredentialUrl, isNull);

    // All 7 UI/UX showcase categories present
    expect(bundle.uiShowcaseCategories.length, 7);
    expect(bundle.uiShowcaseItems.any((i) => i.isBeforeAfter), isTrue);
  });

  test('Project.fromJson supports simplified gallery map for future projects', () {
    final Project dynamicProject = Project.fromJson(<String, dynamic>{
      'id': 'future-app',
      'title': 'Future App',
      'subtitle': 'Extensible schema test',
      'category': 'Personal',
      'status': 'Completed',
      'featured': true,
      'description': 'Added dynamically without UI edits.',
      'technologies': <String>['Flutter', 'Dart'],
      'platforms': <String>['Android', 'iOS', 'Tablet'],
      'gallery': <String, dynamic>{
        'mobile': <String>['assets/projects/future_app/mobile/home.png'],
        'tablet': <String>['assets/projects/future_app/tablet/board.png'],
      },
    });

    expect(dynamicProject.galleryGroups.length, 2);
    expect(dynamicProject.galleryGroups.first.id, 'mobile');
    expect(dynamicProject.galleryGroups.last.id, 'tablet');
    expect(dynamicProject.totalGallerySlots, 2);
  });

  test('EqualHeightGrid.rowSizes avoids single-card orphan rows', () {
    expect(EqualHeightGrid.rowSizes(7, 3), equals(<int>[3, 2, 2]));
    expect(EqualHeightGrid.rowSizes(10, 3), equals(<int>[3, 3, 2, 2]));
    expect(EqualHeightGrid.rowSizes(4, 3), equals(<int>[2, 2]));
    expect(EqualHeightGrid.rowSizes(4, 2), equals(<int>[2, 2]));
    expect(EqualHeightGrid.rowSizes(6, 3), equals(<int>[3, 3]));
  });
}
