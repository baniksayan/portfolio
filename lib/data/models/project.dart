/// Describes a single screenshot/visual slot, whether uploaded or awaiting upload.
class ProjectMediaItem {
  const ProjectMediaItem({
    required this.id,
    required this.title,
    required this.assetPath,
    required this.expectedFilename,
    required this.aspectRatio,
    required this.recommendedDimensions,
    this.description = '',
    this.deviceType = 'mobile',
    this.orientation = 'portrait',
    this.wireframeKind = 'dashboard',
  });

  final String id;
  final String title;
  final String assetPath;
  final String expectedFilename;
  final double aspectRatio;
  final String recommendedDimensions;
  final String description;

  /// One of: `mobile`, `tablet`, `desktop`, `web`, `kds`, `portrait`, `landscape`.
  final String deviceType;
  final String orientation;
  final String wireframeKind;

  factory ProjectMediaItem.fromJson(Map<String, dynamic> json) {
    final String path = (json['assetPath'] as String?) ?? '';
    final String fallbackFilename =
        path.contains('/') ? path.split('/').last : path;
    final num ratioRaw = (json['aspectRatio'] as num?) ?? 1.6;
    final double ratio = ratioRaw <= 0 ? 1.6 : ratioRaw.toDouble();

    return ProjectMediaItem(
      id: (json['id'] as String?) ?? fallbackFilename,
      title: (json['title'] as String?) ?? 'Application Screen',
      assetPath: path,
      expectedFilename: (json['expectedFilename'] as String?) ?? fallbackFilename,
      aspectRatio: ratio,
      recommendedDimensions:
          (json['recommendedDimensions'] as String?) ?? '1200 × 900 px',
      description: (json['description'] as String?) ?? '',
      deviceType: (json['deviceType'] as String?) ?? 'mobile',
      orientation: (json['orientation'] as String?) ?? 'portrait',
      wireframeKind: (json['wireframeKind'] as String?) ?? 'dashboard',
    );
  }
}

/// A distinct gallery category inside a project (e.g. Mobile, Tablet, KDS, Desktop).
///
/// Keeping galleries strictly grouped ensures mobile and tablet screenshots are
/// never mixed or stretched across incompatible aspect ratios.
class ProjectGalleryGroup {
  const ProjectGalleryGroup({
    required this.id,
    required this.label,
    required this.deviceType,
    required this.description,
    required this.items,
  });

  final String id;
  final String label;
  final String deviceType;
  final String description;
  final List<ProjectMediaItem> items;

  factory ProjectGalleryGroup.fromJson(Map<String, dynamic> json) {
    return ProjectGalleryGroup(
      id: (json['id'] as String?) ?? '',
      label: (json['label'] as String?) ?? 'Gallery',
      deviceType: (json['deviceType'] as String?) ?? 'mobile',
      description: (json['description'] as String?) ?? '',
      items: (json['items'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(ProjectMediaItem.fromJson)
          .toList(growable: false),
    );
  }
}

/// Optional demo video metadata attached to a project.
class ProjectVideoItem {
  const ProjectVideoItem({
    required this.title,
    required this.url,
    this.caption = '',
  });

  final String title;
  final String url;
  final String caption;

  factory ProjectVideoItem.fromJson(Map<String, dynamic> json) {
    return ProjectVideoItem(
      title: (json['title'] as String?) ?? 'Demo Video',
      url: (json['url'] as String?) ?? '',
      caption: (json['caption'] as String?) ?? '',
    );
  }
}

/// Optional companion repository link attached to a non-confidential project.
class ProjectRepoLink {
  const ProjectRepoLink({
    required this.label,
    required this.url,
  });

  final String label;
  final String url;

  factory ProjectRepoLink.fromJson(Map<String, dynamic> json) {
    return ProjectRepoLink(
      label: (json['label'] as String?) ?? 'Repository',
      url: (json['url'] as String?) ?? '',
    );
  }
}

/// Typed, infinitely extensible project model loaded from `assets/data/projects.json`.
class Project {
  const Project({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.status,
    required this.featured,
    required this.isConfidential,
    required this.projectType,
    required this.description,
    required this.features,
    required this.technologies,
    required this.platforms,
    required this.cover,
    required this.galleryGroups,
    this.company,
    this.architecture,
    this.startDate,
    this.endDate,
    this.roleSummary,
    this.highlights = const <String>[],
    this.repositoryUrl,
    this.companionRepositories = const <ProjectRepoLink>[],
    this.liveUrl,
    this.confidentialityNotice,
    this.accentHex,
    this.videos = const <ProjectVideoItem>[],
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String status;
  final bool featured;
  final bool isConfidential;
  final String? company;
  final String projectType;
  final String? architecture;
  final String? startDate;
  final String? endDate;
  final String description;
  final String? roleSummary;
  final List<String> highlights;
  final List<String> features;
  final List<String> technologies;
  final List<String> platforms;
  final String? repositoryUrl;
  final List<ProjectRepoLink> companionRepositories;
  final String? liveUrl;
  final String? confidentialityNotice;
  final String? accentHex;
  final ProjectMediaItem cover;
  final List<ProjectGalleryGroup> galleryGroups;
  final List<ProjectVideoItem> videos;

  /// Safe public repository link — always `null` for confidential company projects.
  String? get publicRepositoryUrl {
    if (isConfidential) return null;
    final String? trimmed = repositoryUrl?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  /// Safe companion repository links — always empty for confidential projects.
  List<ProjectRepoLink> get publicCompanionRepositories {
    if (isConfidential) return const <ProjectRepoLink>[];
    return companionRepositories
        .where((r) => r.url.trim().isNotEmpty)
        .toList(growable: false);
  }

  String? get validLiveUrl {
    final String? trimmed = liveUrl?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  String get dateRangeLabel {
    final String start = (startDate ?? '').trim();
    final String end = (endDate ?? '').trim();
    if (start.isEmpty) return '';
    if (end.isEmpty) return '$start – Present';
    if (start == end) return start;
    return '$start – $end';
  }

  int get totalGallerySlots =>
      galleryGroups.fold<int>(0, (sum, group) => sum + group.items.length);

  factory Project.fromJson(Map<String, dynamic> json) {
    final String id = (json['id'] as String?) ?? 'project';
    final List<ProjectGalleryGroup> groups = _parseGalleryGroups(json);
    final Map<String, dynamic>? coverJson =
        json['cover'] as Map<String, dynamic>?;
    final ProjectMediaItem cover = coverJson != null
        ? ProjectMediaItem.fromJson(coverJson)
        : ProjectMediaItem(
            id: '$id-cover',
            title: (json['title'] as String?) ?? id,
            assetPath: (json['coverImage'] as String?) ??
                'assets/projects/$id/cover.png',
            expectedFilename: 'cover.png',
            aspectRatio: 16 / 10,
            recommendedDimensions: '1600 × 1000 px',
            deviceType: 'desktop',
            orientation: 'landscape',
            wireframeKind: 'dashboard',
          );

    return Project(
      id: id,
      title: (json['title'] as String?) ?? 'Untitled Project',
      subtitle: (json['subtitle'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'Personal',
      status: (json['status'] as String?) ?? 'Ongoing',
      featured: (json['featured'] as bool?) ?? false,
      isConfidential: (json['isConfidential'] as bool?) ?? false,
      company: json['company'] as String?,
      projectType: (json['projectType'] as String?) ?? 'Application',
      architecture: json['architecture'] as String?,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      description: (json['description'] as String?) ?? '',
      roleSummary: json['roleSummary'] as String?,
      highlights: _readStringList(json['highlights']),
      features: _readStringList(json['features']),
      technologies: _readStringList(json['technologies']),
      platforms: _readStringList(json['platforms']),
      repositoryUrl: json['repositoryUrl'] as String?,
      companionRepositories:
          (json['companionRepositories'] as List<dynamic>? ?? const <dynamic>[])
              .whereType<Map<String, dynamic>>()
              .map(ProjectRepoLink.fromJson)
              .toList(growable: false),
      liveUrl: json['liveUrl'] as String?,
      confidentialityNotice: json['confidentialityNotice'] as String?,
      accentHex: json['accentHex'] as String?,
      cover: cover,
      galleryGroups: groups,
      videos: (json['videos'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(ProjectVideoItem.fromJson)
          .toList(growable: false),
    );
  }
}

List<ProjectGalleryGroup> _parseGalleryGroups(Map<String, dynamic> json) {
  final dynamic rawGroups = json['galleryGroups'];
  if (rawGroups is List<dynamic>) {
    return rawGroups
        .whereType<Map<String, dynamic>>()
        .map(ProjectGalleryGroup.fromJson)
        .toList(growable: false);
  }

  // Fallback support for simplified `"gallery": { "mobile": [...], "tablet": [...] }`.
  final dynamic simpleGallery = json['gallery'];
  if (simpleGallery is Map<String, dynamic>) {
    final List<ProjectGalleryGroup> parsed = <ProjectGalleryGroup>[];
    for (final MapEntry<String, dynamic> entry in simpleGallery.entries) {
      if (entry.value is! List<dynamic>) continue;
      final List<dynamic> list = entry.value as List<dynamic>;
      final String key = entry.key;
      final List<ProjectMediaItem> items = <ProjectMediaItem>[];
      for (final dynamic item in list) {
        if (item is Map<String, dynamic>) {
          items.add(ProjectMediaItem.fromJson(item));
        } else if (item is String && item.isNotEmpty) {
          final String filename =
              item.contains('/') ? item.split('/').last : item;
          items.add(
            ProjectMediaItem(
              id: '$key-$filename',
              title: filename,
              assetPath: item,
              expectedFilename: filename,
              aspectRatio: key == 'mobile' ? 9 / 19.5 : 4 / 3,
              recommendedDimensions:
                  key == 'mobile' ? '1080 × 2340 px' : '2048 × 1536 px',
              deviceType: key,
              orientation: key == 'mobile' ? 'portrait' : 'landscape',
            ),
          );
        }
      }
      if (items.isNotEmpty) {
        parsed.add(
          ProjectGalleryGroup(
            id: key,
            label: _capitalize(key),
            deviceType: key,
            description: '',
            items: items,
          ),
        );
      }
    }
    return parsed;
  }

  return const <ProjectGalleryGroup>[];
}

List<String> _readStringList(Object? value) {
  if (value is List<dynamic>) {
    return value.whereType<String>().toList(growable: false);
  }
  return const <String>[];
}

String _capitalize(String value) {
  if (value.isEmpty) return value;
  return value[0].toUpperCase() + value.substring(1);
}
