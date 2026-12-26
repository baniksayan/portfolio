import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/device_frame.dart';
import '../../../core/widgets/portfolio_image.dart';
import '../../../data/models/project.dart';
import '../../../data/sources/asset_availability_service.dart';
import '../../../shared/widgets/image_lightbox_dialog.dart';

/// Displays screenshots for a single platform gallery group while preserving
/// authentic aspect ratios, keyboard accessibility, and click-to-zoom lightbox preview.
class ProjectGalleryView extends StatelessWidget {
  const ProjectGalleryView({
    super.key,
    required this.project,
    required this.group,
    required this.assets,
    required this.showDeviceFrames,
  });

  final Project project;
  final ProjectGalleryGroup group;
  final AssetAvailabilityService assets;
  final bool showDeviceFrames;

  @override
  Widget build(BuildContext context) {
    final List<LightboxMediaEntry> lightboxItems = group.items
        .map(
          (item) => LightboxMediaEntry(
            title: item.title,
            subtitle: '${project.title} · ${group.label}',
            assetPath: item.assetPath,
            expectedFilename: item.expectedFilename,
            recommendedDimensions: item.recommendedDimensions,
            aspectRatio: item.aspectRatio,
            description: item.description,
            deviceType: item.deviceType,
            orientation: item.orientation,
            wireframeKind: item.wireframeKind,
            isConfidential: project.isConfidential,
          ),
        )
        .toList(growable: false);

    final bool isPortrait = group.deviceType == 'mobile';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (group.description.isNotEmpty) ...[
          Text(
            group.description,
            style: AppTypography.body(size: 15),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final int cols = isPortrait
                ? (constraints.maxWidth >= 980
                    ? 3
                    : constraints.maxWidth >= 600
                        ? 2
                        : 1)
                : (constraints.maxWidth >= 820 ? 2 : 1);
            const double gap = 24;
            final double cardWidth =
                (constraints.maxWidth - gap * (cols - 1)) / cols;

            return Wrap(
              spacing: gap,
              runSpacing: gap + 8,
              children: [
                for (int i = 0; i < group.items.length; i++)
                  SizedBox(
                    width: cardWidth,
                    child: _GalleryItemCard(
                      item: group.items[i],
                      assets: assets,
                      showFrame: showDeviceFrames,
                      accentColor: _parseColor(project.accentHex),
                      onTap: () => ImageLightboxDialog.show(
                        context: context,
                        items: lightboxItems,
                        initialIndex: i,
                        assets: assets,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  static Color _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) return AppColors.electricBlue;
    final String clean = hex.replaceFirst('#', '');
    final int? parsed = int.tryParse(clean, radix: 16);
    if (parsed == null) return AppColors.electricBlue;
    return Color(clean.length == 6 ? 0xFF000000 | parsed : parsed);
  }
}

class _GalleryItemCard extends StatefulWidget {
  const _GalleryItemCard({
    required this.item,
    required this.assets,
    required this.showFrame,
    required this.accentColor,
    required this.onTap,
  });

  final ProjectMediaItem item;
  final AssetAvailabilityService assets;
  final bool showFrame;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  State<_GalleryItemCard> createState() => _GalleryItemCardState();
}

class _GalleryItemCardState extends State<_GalleryItemCard> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final ProjectMediaItem item = widget.item;
    final bool isPortrait = item.aspectRatio < 0.85;
    final Color safeAccent =
        AppColors.readableAccent(widget.accentColor, dark: false);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: InkWell(
          onTap: widget.onTap,
          onFocusChange: (f) => setState(() => _focused = f),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: AppDurations.fast,
                  transform:
                      Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
                  padding: EdgeInsets.all(isPortrait ? 20 : 12),
                  decoration: BoxDecoration(
                    color: AppColors.lightBgAlt,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(
                      color: _focused
                          ? AppColors.focusRingLight
                          : _hovered
                              ? safeAccent.withValues(alpha: 0.45)
                              : AppColors.lightBorder,
                      width: _focused ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isPortrait ? 270 : double.infinity,
                      ),
                      child: DeviceFrame(
                        deviceType: item.deviceType,
                        aspectRatio: item.aspectRatio,
                        showFrame: widget.showFrame,
                        child: PortfolioImage(
                          assets: widget.assets,
                          assetPath: item.assetPath,
                          title: item.title,
                          expectedFilename: item.expectedFilename,
                          recommendedDimensions: item.recommendedDimensions,
                          categoryLabel: isPortrait ? null : item.deviceType,
                          wireframeKind: item.wireframeKind,
                          aspectRatio: item.aspectRatio,
                          accentColor: safeAccent,
                          compact: isPortrait,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: AppTypography.cardTitle(size: 16),
                      ),
                    ),
                    const Icon(
                      Icons.zoom_in_rounded,
                      size: 17,
                      color: AppColors.lightTextMuted,
                    ),
                  ],
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.description,
                    style: AppTypography.bodySmall(),
                  ),
                ],
                if (kDebugMode) ...[
                  const SizedBox(height: 4),
                  SelectableText(
                    item.assetPath,
                    style: AppTypography.monoLabel(
                      color: AppColors.lightTextMuted,
                      size: 10.5,
                    ).copyWith(letterSpacing: 0.1),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
