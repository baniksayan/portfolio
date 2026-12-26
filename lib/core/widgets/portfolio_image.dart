import 'package:flutter/material.dart';

import '../../data/sources/asset_availability_service.dart';
import '../theme/app_colors.dart';
import 'asset_placeholder_card.dart';

/// Displays a real bundled image when present in Flutter's AssetManifest, or
/// gracefully renders [AssetPlaceholderCard] without throwing or logging 404s.
class PortfolioImage extends StatelessWidget {
  const PortfolioImage({
    super.key,
    required this.assets,
    required this.assetPath,
    required this.title,
    required this.expectedFilename,
    required this.recommendedDimensions,
    this.fallbackPaths = const <String>[],
    this.categoryLabel,
    this.wireframeKind = 'dashboard',
    this.aspectRatio,
    this.fit = BoxFit.cover,
    this.dark = false,
    this.compact = false,
    this.accentColor = AppColors.electricBlue,
    this.borderRadius = BorderRadius.zero,
  });

  final AssetAvailabilityService assets;
  final String assetPath;
  final List<String> fallbackPaths;
  final String title;
  final String expectedFilename;
  final String recommendedDimensions;
  final String? categoryLabel;
  final String wireframeKind;
  final double? aspectRatio;
  final BoxFit fit;
  final bool dark;
  final bool compact;
  final Color accentColor;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final String? resolved = assets.firstAvailable(<String>[
      assetPath,
      ...fallbackPaths,
    ]);

    if (resolved == null) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: AssetPlaceholderCard(
          title: title,
          assetPath: assetPath,
          expectedFilename: expectedFilename,
          recommendedDimensions: recommendedDimensions,
          categoryLabel: categoryLabel,
          wireframeKind: wireframeKind,
          dark: dark,
          compact: compact,
          accentColor: accentColor,
          aspectRatio: aspectRatio,
        ),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        resolved,
        fit: fit,
        filterQuality: FilterQuality.medium,
        semanticLabel: title,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOut,
            child: child,
          );
        },
        errorBuilder: (context, _, _) {
          return AssetPlaceholderCard(
            title: title,
            assetPath: assetPath,
            expectedFilename: expectedFilename,
            recommendedDimensions: recommendedDimensions,
            categoryLabel: categoryLabel,
            wireframeKind: wireframeKind,
            dark: dark,
            compact: compact,
            accentColor: accentColor,
            aspectRatio: aspectRatio,
          );
        },
      ),
    );
  }
}
