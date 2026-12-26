/// Entry for the dedicated UI/UX Showcase section loaded from
/// `assets/data/ui_showcase.json`.
class UiShowcaseItem {
  const UiShowcaseItem({
    required this.id,
    required this.title,
    required this.category,
    required this.projectId,
    required this.projectName,
    required this.deviceType,
    required this.orientation,
    required this.aspectRatio,
    required this.recommendedDimensions,
    required this.assetPath,
    required this.expectedFilename,
    required this.description,
    this.wireframeKind = 'dashboard',
    this.isBeforeAfter = false,
    this.beforeAssetPath,
    this.afterAssetPath,
    this.beforeLabel = 'Before',
    this.afterLabel = 'After',
    this.isConfidential = false,
  });

  final String id;
  final String title;
  final String category;
  final String projectId;
  final String projectName;
  final String deviceType;
  final String orientation;
  final double aspectRatio;
  final String recommendedDimensions;
  final String assetPath;
  final String expectedFilename;
  final String description;
  final String wireframeKind;
  final bool isBeforeAfter;
  final String? beforeAssetPath;
  final String? afterAssetPath;
  final String beforeLabel;
  final String afterLabel;
  final bool isConfidential;

  factory UiShowcaseItem.fromJson(Map<String, dynamic> json) {
    final String path = (json['assetPath'] as String?) ?? '';
    final String fallbackFilename =
        path.contains('/') ? path.split('/').last : path;
    final num ratioRaw = (json['aspectRatio'] as num?) ?? 1.6;

    return UiShowcaseItem(
      id: (json['id'] as String?) ?? fallbackFilename,
      title: (json['title'] as String?) ?? 'UI Showcase',
      category: (json['category'] as String?) ?? 'Mobile Application UI',
      projectId: (json['projectId'] as String?) ?? '',
      projectName: (json['projectName'] as String?) ?? '',
      deviceType: (json['deviceType'] as String?) ?? 'mobile',
      orientation: (json['orientation'] as String?) ?? 'portrait',
      aspectRatio: ratioRaw <= 0 ? 1.6 : ratioRaw.toDouble(),
      recommendedDimensions:
          (json['recommendedDimensions'] as String?) ?? '1200 × 900 px',
      assetPath: path,
      expectedFilename: (json['expectedFilename'] as String?) ?? fallbackFilename,
      description: (json['description'] as String?) ?? '',
      wireframeKind: (json['wireframeKind'] as String?) ?? 'dashboard',
      isBeforeAfter: (json['isBeforeAfter'] as bool?) ?? false,
      beforeAssetPath: json['beforeAssetPath'] as String?,
      afterAssetPath: json['afterAssetPath'] as String?,
      beforeLabel: (json['beforeLabel'] as String?) ?? 'Before',
      afterLabel: (json['afterLabel'] as String?) ?? 'After',
      isConfidential: (json['isConfidential'] as bool?) ?? false,
    );
  }
}
