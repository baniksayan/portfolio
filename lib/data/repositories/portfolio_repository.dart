import '../models/certification.dart';
import '../models/experience_item.dart';
import '../models/github_repo.dart';
import '../models/profile_data.dart';
import '../models/project.dart';
import '../models/skill_category.dart';
import '../models/ui_showcase_item.dart';
import '../sources/asset_availability_service.dart';
import '../sources/local_json_data_source.dart';

/// Immutable snapshot of all portfolio content loaded from JSON assets.
class PortfolioBundle {
  const PortfolioBundle({
    required this.profile,
    required this.experience,
    required this.projects,
    required this.skills,
    required this.certifications,
    required this.githubRepos,
    required this.uiShowcaseCategories,
    required this.uiShowcaseItems,
    required this.assets,
  });

  final ProfileData profile;
  final List<ExperienceItem> experience;
  final List<Project> projects;
  final List<SkillCategory> skills;
  final List<Certification> certifications;
  final List<GithubRepo> githubRepos;
  final List<String> uiShowcaseCategories;
  final List<UiShowcaseItem> uiShowcaseItems;
  final AssetAvailabilityService assets;

  Project? findProjectById(String id) {
    for (final Project project in projects) {
      if (project.id == id) return project;
    }
    return null;
  }

  List<String> get projectCategories {
    final Set<String> seen = <String>{};
    for (final Project p in projects) {
      if (p.category.isNotEmpty) seen.add(p.category);
    }
    return seen.toList(growable: false);
  }
}

/// Repository that aggregates local JSON content and asset availability checks.
class PortfolioRepository {
  PortfolioRepository({
    LocalJsonDataSource? dataSource,
    this._assetsFuture,
  }) : _dataSource = dataSource ?? LocalJsonDataSource();

  final LocalJsonDataSource _dataSource;
  final Future<AssetAvailabilityService>? _assetsFuture;

  PortfolioBundle? _cache;

  Future<PortfolioBundle> load({bool forceRefresh = false}) async {
    if (!forceRefresh && _cache != null) return _cache!;

    final results = await Future.wait<Object>(<Future<Object>>[
      _dataSource.loadMap('assets/data/profile.json'),
      _dataSource.loadObjectList('assets/data/experience.json', rootKey: 'items'),
      _dataSource.loadObjectList('assets/data/projects.json', rootKey: 'projects'),
      _dataSource.loadObjectList('assets/data/skills.json', rootKey: 'categories'),
      _dataSource.loadObjectList(
        'assets/data/certifications.json',
        rootKey: 'certifications',
      ),
      _dataSource.loadObjectList('assets/data/github_repos.json', rootKey: 'repositories'),
      _dataSource.loadMap('assets/data/ui_showcase.json'),
      _assetsFuture ?? AssetAvailabilityService.load(),
    ]);

    final Map<String, dynamic> profileJson = results[0] as Map<String, dynamic>;
    final List<Map<String, dynamic>> experienceJson =
        results[1] as List<Map<String, dynamic>>;
    final List<Map<String, dynamic>> projectsJson =
        results[2] as List<Map<String, dynamic>>;
    final List<Map<String, dynamic>> skillsJson =
        results[3] as List<Map<String, dynamic>>;
    final List<Map<String, dynamic>> certsJson =
        results[4] as List<Map<String, dynamic>>;
    final List<Map<String, dynamic>> reposJson =
        results[5] as List<Map<String, dynamic>>;
    final Map<String, dynamic> showcaseJson = results[6] as Map<String, dynamic>;
    final AssetAvailabilityService assets = results[7] as AssetAvailabilityService;

    final List<String> showcaseCategories =
        (showcaseJson['categories'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<String>()
            .toList(growable: false);
    final List<UiShowcaseItem> showcaseItems =
        (showcaseJson['items'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(UiShowcaseItem.fromJson)
            .toList(growable: false);

    final PortfolioBundle bundle = PortfolioBundle(
      profile: ProfileData.fromJson(profileJson),
      experience: experienceJson.map(ExperienceItem.fromJson).toList(growable: false),
      projects: projectsJson.map(Project.fromJson).toList(growable: false),
      skills: skillsJson.map(SkillCategory.fromJson).toList(growable: false),
      certifications: certsJson.map(Certification.fromJson).toList(growable: false),
      githubRepos: reposJson.map(GithubRepo.fromJson).toList(growable: false),
      uiShowcaseCategories: showcaseCategories,
      uiShowcaseItems: showcaseItems,
      assets: assets,
    );

    _cache = bundle;
    return bundle;
  }
}
