import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/device_frame.dart';
import '../../../core/widgets/equal_height_grid.dart';
import '../../../core/widgets/portfolio_image.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/ui_showcase_item.dart';
import '../../../data/sources/asset_availability_service.dart';
import '../../../shared/widgets/image_lightbox_dialog.dart';
import '../../../shared/widgets/tag_pill.dart';

/// Dedicated multi-platform UI/UX showcase with equal-height cards,
/// keyboard-accessible filters, and an accessible Before/After comparison slider.
class UiShowcaseSection extends StatelessWidget {
  const UiShowcaseSection({
    super.key,
    required this.categories,
    required this.items,
    required this.assets,
    required this.selectedCategory,
    required this.onSelectCategory,
    required this.onOpenProject,
  });

  final List<String> categories;
  final List<UiShowcaseItem> items;
  final AssetAvailabilityService assets;
  final String selectedCategory;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<String> onOpenProject;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final List<String> filterList = <String>['All', ...categories];
    final List<UiShowcaseItem> filtered = selectedCategory == 'All'
        ? items
        : items
            .where((item) => item.category == selectedCategory)
            .toList(growable: false);

    final List<LightboxMediaEntry> lightboxEntries = filtered
        .map(
          (item) => LightboxMediaEntry(
            title: item.title,
            subtitle: '${item.category} · ${item.projectName}',
            assetPath: item.assetPath,
            expectedFilename: item.expectedFilename,
            recommendedDimensions: item.recommendedDimensions,
            aspectRatio: item.aspectRatio,
            description: item.description,
            deviceType: item.deviceType,
            orientation: item.orientation,
            wireframeKind: item.wireframeKind,
            isBeforeAfter: item.isBeforeAfter,
            beforeAssetPath: item.beforeAssetPath,
            afterAssetPath: item.afterAssetPath,
            beforeLabel: item.beforeLabel,
            afterLabel: item.afterLabel,
            isConfidential: item.isConfidential,
          ),
        )
        .toList(growable: false);

    return Container(
      width: double.infinity,
      color: AppColors.lightBgAlt,
      padding: EdgeInsets.symmetric(
        horizontal: AppBreakpoints.horizontalPadding(width),
        vertical: AppSpacing.sectionVertical(width),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                eyebrow: 'UI/UX Showcase',
                title:
                    'Beyond mobile: tablet, desktop, web, and responsive craft.',
                subtitle:
                    'Each visual preserves its native device proportions. ServiceWorks mobile and tablet implementations remain strictly separate. Select any card for full-resolution preview.',
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final String category in filterList)
                    _ShowcaseChip(
                      label: category,
                      selected: selectedCategory == category,
                      onTap: () => onSelectCategory(category),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              AnimatedSwitcher(
                duration: AppDurations.normal,
                child: LayoutBuilder(
                  key: ValueKey<String>(selectedCategory),
                  builder: (context, constraints) {
                    final int cols = constraints.maxWidth >= 980 ? 2 : 1;
                    return EqualHeightGrid(
                      maxColumns: cols,
                      spacing: 24,
                      runSpacing: 24,
                      children: [
                        for (int i = 0; i < filtered.length; i++)
                          _ShowcaseCard(
                            item: filtered[i],
                            assets: assets,
                            onOpenLightbox: () => ImageLightboxDialog.show(
                              context: context,
                              items: lightboxEntries,
                              initialIndex: i,
                              assets: assets,
                            ),
                            onOpenProject: filtered[i].projectId.isNotEmpty
                                ? () => onOpenProject(filtered[i].projectId)
                                : null,
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShowcaseChip extends StatefulWidget {
  const _ShowcaseChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_ShowcaseChip> createState() => _ShowcaseChipState();
}

class _ShowcaseChipState extends State<_ShowcaseChip> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: widget.selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onFocusChange: (f) => setState(() => _focused = f),
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: AnimatedContainer(
            duration: AppDurations.fast,
            constraints: const BoxConstraints(minHeight: 38),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: widget.selected ? AppColors.electricBlue : Colors.white,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              border: Border.all(
                color: _focused
                    ? AppColors.focusRingLight
                    : widget.selected
                        ? AppColors.electricBlue
                        : AppColors.lightBorder,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Text(
              widget.label,
              style: AppTypography.bodySmall().copyWith(
                fontSize: 12.5,
                fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w500,
                color: widget.selected
                    ? Colors.white
                    : AppColors.lightTextSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShowcaseCard extends StatefulWidget {
  const _ShowcaseCard({
    required this.item,
    required this.assets,
    required this.onOpenLightbox,
    this.onOpenProject,
  });

  final UiShowcaseItem item;
  final AssetAvailabilityService assets;
  final VoidCallback onOpenLightbox;
  final VoidCallback? onOpenProject;

  @override
  State<_ShowcaseCard> createState() => _ShowcaseCardState();
}

class _ShowcaseCardState extends State<_ShowcaseCard> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final UiShowcaseItem item = widget.item;
    final bool isPortrait = item.aspectRatio < 0.85;

    final Widget previewFrame = Container(
      height: 290,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      child: Center(
        child: item.isBeforeAfter
            ? FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: 400,
                  child: AspectRatio(
                    aspectRatio: item.aspectRatio,
                    child: BeforeAfterSlider(
                      assets: widget.assets,
                      beforePath: item.beforeAssetPath ?? item.assetPath,
                      afterPath: item.afterAssetPath ?? item.assetPath,
                      beforeLabel: item.beforeLabel,
                      afterLabel: item.afterLabel,
                      title: item.title,
                      recommendedDimensions: item.recommendedDimensions,
                      compact: true,
                    ),
                  ),
                ),
              )
            : FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: isPortrait ? 180 : 420,
                  child: DeviceFrame(
                    deviceType: item.deviceType,
                    aspectRatio: item.aspectRatio,
                    showFrame: true,
                    child: PortfolioImage(
                      assets: widget.assets,
                      assetPath: item.assetPath,
                      title: isPortrait ? '' : item.projectName,
                      expectedFilename: item.expectedFilename,
                      recommendedDimensions: item.recommendedDimensions,
                      categoryLabel: isPortrait ? null : item.deviceType,
                      wireframeKind: item.wireframeKind,
                      aspectRatio: item.aspectRatio,
                      compact: isPortrait,
                    ),
                  ),
                ),
              ),
      ),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: _focused
                ? AppColors.focusRingLight
                : _hovered
                    ? AppColors.electricBlue.withValues(alpha: 0.42)
                    : AppColors.lightBorder,
            width: _focused ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A)
                  .withValues(alpha: _hovered ? 0.08 : 0.03),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Material(
              color: const Color(0xFFF3F6FB),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppSpacing.radiusLg - 1),
              ),
              child: item.isBeforeAfter
                  ? previewFrame
                  : Semantics(
                      button: true,
                      label: 'Inspect ${item.title} full view',
                      child: InkWell(
                        onTap: widget.onOpenLightbox,
                        onFocusChange: (f) => setState(() => _focused = f),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppSpacing.radiusLg - 1),
                        ),
                        child: ExcludeSemantics(child: previewFrame),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      TagPill(
                        label: item.category,
                        compact: true,
                        backgroundColor:
                            AppColors.electricBlue.withValues(alpha: 0.08),
                        borderColor:
                            AppColors.electricBlue.withValues(alpha: 0.22),
                        textColor: AppColors.electricBlueStrong,
                      ),
                      TagPill(
                        label: '${item.deviceType} · ${item.orientation}',
                        mono: true,
                        compact: true,
                      ),
                      if (item.isConfidential)
                        const TagPill(
                          label: 'Confidential Preview',
                          icon: Icons.lock_outline_rounded,
                          compact: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    item.title,
                    style: AppTypography.cardTitle(size: 18),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.description,
                    style: AppTypography.body(size: 14),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: widget.onOpenLightbox,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          minimumSize: const Size(44, 40),
                          foregroundColor: AppColors.electricBlueStrong,
                        ),
                        icon: const Icon(Icons.zoom_in_rounded, size: 17),
                        label: const Text('Inspect Full View'),
                      ),
                      if (widget.onOpenProject != null)
                        TextButton.icon(
                          onPressed: widget.onOpenProject,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            minimumSize: const Size(44, 40),
                            foregroundColor: AppColors.lightTextSecondary,
                          ),
                          icon: const Icon(
                            Icons.arrow_outward_rounded,
                            size: 16,
                          ),
                          label: Text(item.projectName),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
