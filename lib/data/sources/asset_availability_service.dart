import 'package:flutter/services.dart';

/// Checks which declared assets actually exist in the compiled Flutter bundle.
///
/// Using Flutter's `AssetManifest` prevents noisy 404 console errors on Flutter
/// Web when placeholder slots await real uploaded screenshots or resume PDFs.
class AssetAvailabilityService {
  AssetAvailabilityService._(this._availableAssets);

  final Set<String> _availableAssets;

  /// Creates an instance from Flutter's bundled `AssetManifest`.
  static Future<AssetAvailabilityService> load({AssetBundle? bundle}) async {
    try {
      final AssetManifest manifest =
          await AssetManifest.loadFromAssetBundle(bundle ?? rootBundle);
      return AssetAvailabilityService._(manifest.listAssets().toSet());
    } catch (_) {
      return AssetAvailabilityService._(const <String>{});
    }
  }

  /// Creates an instance with a fixed set (useful for tests).
  factory AssetAvailabilityService.fromSet(Set<String> assets) {
    return AssetAvailabilityService._(assets);
  }

  bool exists(String? assetPath) {
    if (assetPath == null || assetPath.trim().isEmpty) return false;
    return _availableAssets.contains(assetPath.trim());
  }

  /// Returns the first existing asset path from [candidates], or `null`.
  String? firstAvailable(Iterable<String> candidates) {
    for (final String path in candidates) {
      if (exists(path)) return path;
    }
    return null;
  }

  int get totalBundledAssets => _availableAssets.length;
}
