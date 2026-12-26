import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/external_link_helper.dart';
import '../../../core/widgets/portfolio_image.dart';
import '../../../data/models/project.dart';
import '../../../data/sources/asset_availability_service.dart';
import '../../../shared/widgets/tag_pill.dart';

/// Reusable equal-height, keyboard-focusable card displaying any project from
/// `assets/data/projects.json`.
class ProjectCard extends StatefulWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.assets,
    required this.onTap,
  });

  final Project project;
  final AssetAvailabilityService assets;
  final VoidCallback onTap;

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _hovered = false;
  bool _focused = false;

  Color _accentColor() {
    final String? hex = widget.project.accentHex;
    if (hex == null || hex.isEmpty) return AppColors.electricBlue;
    final String clean = hex.replaceFirst('#', '');
    final int? parsed = int.tryParse(clean, radix: 16);
    if (parsed == null) return AppColors.electricBlue;
    final Color raw = Color(clean.length == 6 ? 0xFF000000 | parsed : parsed);
    return AppColors.readableAccent(raw, dark: false);
  }

  @override
  Widget build(BuildContext context) {
    final Project p = widget.project;
    final Color accent = _accentColor();
    final String? repoUrl = p.publicRepositoryUrl;
    final String? liveUrl = p.validLiveUrl;
    final List<String> previewTech =
        p.technologies.take(4).toList(growable: false);
    final int extraTech = p.technologies.length - previewTech.length;
    final bool hasHighlight = _hovered || _focused;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: _focused
                ? AppColors.focusRingLight
                : hasHighlight
                    ? accent.withValues(alpha: 0.45)
                    : AppColors.lightBorder,
            width: _focused ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A)
                  .withValues(alpha: hasHighlight ? 0.10 : 0.04),
              blurRadius: hasHighlight ? 28 : 16,
              offset: Offset(0, hasHighlight ? 12 : 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg - 1),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg - 1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Main clickable case-study area
                InkWell(
                    onTap: widget.onTap,
                    onFocusChange: (f) => setState(() => _focused = f),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AspectRatio(
                          aspectRatio: 16 / 10,
                          child: Container(
                            color: const Color(0xFFF3F6FB),
                            padding: const EdgeInsets.all(14),
                            child: AnimatedScale(
                              scale: _hovered ? 1.03 : 1.0,
                              duration: AppDurations.normal,
                              curve: Curves.easeOutCubic,
                              child: p.cover.aspectRatio < 0.85
                                  ? Center(
                                      child: AspectRatio(
                                        aspectRatio:
                                            p.cover.aspectRatio.clamp(0.44, 0.7),
                                        child: PortfolioImage(
                                          assets: widget.assets,
                                          assetPath: p.cover.assetPath,
                                          title: '',
                                          expectedFilename:
                                              p.cover.expectedFilename,
                                          recommendedDimensions:
                                              p.cover.recommendedDimensions,
                                          wireframeKind: p.cover.wireframeKind,
                                          aspectRatio: p.cover.aspectRatio,
                                          accentColor: accent,
                                          compact: true,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    )
                                  : PortfolioImage(
                                      assets: widget.assets,
                                      assetPath: p.cover.assetPath,
                                      title: p.title,
                                      expectedFilename: p.cover.expectedFilename,
                                      recommendedDimensions:
                                          p.cover.recommendedDimensions,
                                      categoryLabel: p.isConfidential
                                          ? 'Confidential'
                                          : p.category,
                                      wireframeKind: p.cover.wireframeKind,
                                      aspectRatio: p.cover.aspectRatio,
                                      accentColor: accent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.lg,
                            AppSpacing.lg,
                            AppSpacing.md,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  TagPill(
                                    label: p.category,
                                    compact: true,
                                    backgroundColor:
                                        accent.withValues(alpha: 0.08),
                                    borderColor: accent.withValues(alpha: 0.25),
                                    textColor: accent,
                                  ),
                                  TagPill.status(p.status),
                                  if (p.isConfidential)
                                    const TagPill(
                                      label: 'Confidential',
                                      icon: Icons.lock_outline_rounded,
                                      compact: true,
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm + 2),
                              Text(
                                p.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.cardTitle(size: 20),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodySmall(),
                              ),
                              const SizedBox(height: AppSpacing.sm + 2),
                              Text(
                                p.description.split('\n\n').first,
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.body(size: 14),
                              ),
                              if (p.galleryGroups.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.md),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 4,
                                  children: [
                                    for (final ProjectGalleryGroup g
                                        in p.galleryGroups)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            _deviceIcon(g.deviceType),
                                            size: 13.5,
                                            color: AppColors.lightTextMuted,
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              '${g.label} (${g.items.length})',
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.monoLabel(
                                                color: AppColors.lightTextMuted,
                                                size: 10.5,
                                              ).copyWith(letterSpacing: 0.2),
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: AppSpacing.md),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final String tech in previewTech)
                                    TagPill(label: tech, compact: true),
                                  if (extraTech > 0)
                                    TagPill(
                                      label: '+$extraTech',
                                      compact: true,
                                      mono: true,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                const Divider(color: AppColors.lightBorder, height: 1),
                // Bottom action strip locked cleanly across cards in the same row
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg - 6,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: ExcludeSemantics(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: widget.onTap,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 10,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'View Case Study',
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.label(
                                        color: AppColors.electricBlueStrong,
                                      ).copyWith(fontSize: 13.5),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  AnimatedSlide(
                                    offset: Offset(_hovered ? 0.22 : 0, 0),
                                    duration: AppDurations.fast,
                                    child: const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 16,
                                      color: AppColors.electricBlueStrong,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (liveUrl != null)
                        Semantics(
                          link: true,
                          label: 'Open live website for ${p.title}',
                          child: IconButton(
                            tooltip: 'Open Live Website',
                            constraints: const BoxConstraints(
                              minWidth: 44,
                              minHeight: 44,
                            ),
                            onPressed: () =>
                                ExternalLinkHelper.openUrl(liveUrl),
                            icon: const Icon(
                              Icons.open_in_new_rounded,
                              size: 18,
                              color: AppColors.lightTextSecondary,
                            ),
                          ),
                        ),
                      if (repoUrl != null)
                        Semantics(
                          link: true,
                          label: 'View public repository for ${p.title}',
                          child: IconButton(
                            tooltip: 'View Public Repository on GitHub',
                            constraints: const BoxConstraints(
                              minWidth: 44,
                              minHeight: 44,
                            ),
                            onPressed: () =>
                                ExternalLinkHelper.openUrl(repoUrl),
                            icon: const Icon(
                              Icons.code_rounded,
                              size: 19,
                              color: AppColors.lightTextSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static IconData _deviceIcon(String type) {
    return switch (type) {
      'tablet' => Icons.tablet_mac_rounded,
      'kds' => Icons.monitor_rounded,
      'web' => Icons.language_rounded,
      'desktop' => Icons.desktop_windows_rounded,
      _ => Icons.smartphone_rounded,
    };
  }
}
