import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/experience_calculator.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/experience_item.dart';
import '../../../data/models/project.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/tag_pill.dart';

/// Vertical timeline presenting verified professional experience and linking
/// cleanly to authorized company project case studies.
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({
    super.key,
    required this.items,
    required this.projects,
    required this.experienceStartDate,
    required this.onOpenProject,
  });

  final List<ExperienceItem> items;
  final List<Project> projects;
  final DateTime experienceStartDate;
  final ValueChanged<String> onOpenProject;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final String liveDuration =
        ExperienceCalculator.formatExact(experienceStartDate);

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
                eyebrow: 'Professional Experience',
                title: 'Production Flutter engineering in team environments.',
                subtitle:
                    'Clear separation between confidential company product contributions and personal open-source projects.',
              ),
              const SizedBox(height: AppSpacing.xxl),
              for (int i = 0; i < items.length; i++)
                _ExperienceTimelineCard(
                  item: items[i],
                  durationSuffix: items[i].isCurrent ? liveDuration : null,
                  projects: projects
                      .where((p) => items[i].associatedProjectIds.contains(p.id))
                      .toList(growable: false),
                  isLast: i == items.length - 1,
                  showTimelineRail: items.length > 1,
                  onOpenProject: onOpenProject,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExperienceTimelineCard extends StatelessWidget {
  const _ExperienceTimelineCard({
    required this.item,
    required this.projects,
    required this.isLast,
    required this.showTimelineRail,
    required this.onOpenProject,
    this.durationSuffix,
  });

  final ExperienceItem item;
  final List<Project> projects;
  final bool isLast;
  final bool showTimelineRail;
  final String? durationSuffix;
  final ValueChanged<String> onOpenProject;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool compact = width < 680;

    final Widget card = Container(
      padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.company,
                    style: AppTypography.cardTitle(size: 24),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.role,
                    style: AppTypography.bodyLarge().copyWith(
                      color: AppColors.electricBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  TagPill(
                    label: durationSuffix != null
                        ? '${item.duration} · $durationSuffix'
                        : item.duration,
                    mono: true,
                    backgroundColor:
                        AppColors.electricBlue.withValues(alpha: 0.08),
                    borderColor:
                        AppColors.electricBlue.withValues(alpha: 0.24),
                    textColor: AppColors.electricBlue,
                  ),
                  TagPill(label: item.employmentType),
                  TagPill(label: item.workMode),
                  TagPill(
                    label: item.location,
                    icon: Icons.location_on_outlined,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(item.summary, style: AppTypography.body(size: 15.5)),
          const SizedBox(height: AppSpacing.lg),
          const Divider(color: AppColors.lightBorder, height: 1),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'KEY RESPONSIBILITIES',
            style: AppTypography.monoLabel(
              color: AppColors.lightTextMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final int cols = constraints.maxWidth >= 760 ? 2 : 1;
              const double gap = 14;
              final double colWidth =
                  (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: 10,
                children: [
                  for (final String r in item.responsibilities)
                    SizedBox(
                      width: colWidth,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 7),
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.electricBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              r,
                              style: AppTypography.body(size: 14.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
          if (item.technologies.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final String tech in item.technologies)
                  TagPill(label: tech, compact: true),
              ],
            ),
          ],
          if (projects.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.lightBgAlt,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: AppColors.lightBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 15,
                        color: AppColors.lightTextMuted,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          'ASSOCIATED COMPANY PRODUCTS (CONFIDENTIAL SOURCE CODE)',
                          style: AppTypography.monoLabel(
                            color: AppColors.lightTextMuted,
                            size: 10.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm + 2),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final Project p in projects)
                        PortfolioButton(
                          label: 'View ${p.title}',
                          trailingIcon: Icons.arrow_forward_rounded,
                          compact: true,
                          variant: PortfolioButtonVariant.lightOutline,
                          onPressed: () => onOpenProject(p.id),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    if (compact || !showTimelineRail) {
      return Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.xl),
        child: card,
      );
    }

    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: 7,
            top: 40,
            bottom: 0,
            child: Container(
              width: 2,
              color: AppColors.lightBorderStrong,
            ),
          ),
        Positioned(
          left: 0,
          top: 28,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.accentGradient,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.electricBlue.withValues(alpha: 0.35),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(
            left: 16 + AppSpacing.lg,
            bottom: isLast ? 0 : AppSpacing.xl,
          ),
          child: card,
        ),
      ],
    );
  }
}
