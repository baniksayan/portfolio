import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/experience_calculator.dart';
import '../../../core/widgets/portfolio_image.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/profile_data.dart';
import '../../../data/sources/asset_availability_service.dart';
import '../../../shared/widgets/tag_pill.dart';

/// Editorial light-mode About section presenting narrative, technical interests,
/// development philosophy, optional 16:9 secondary image, and career timeline.
class AboutSection extends StatelessWidget {
  const AboutSection({
    super.key,
    required this.profile,
    required this.assets,
  });

  final ProfileData profile;
  final AssetAvailabilityService assets;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool wide = width >= 960;
    final String expExact =
        ExperienceCalculator.formatExact(profile.experienceStartDate);

    return Container(
      width: double.infinity,
      color: AppColors.lightBg,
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
                eyebrow: 'About Me',
                title: 'Engineering thoughtful interfaces across every screen size.',
                subtitle:
                    'Combining Flutter architecture discipline with meticulous UI/UX implementation across mobile, tablet, and web products.',
              ),
              const SizedBox(height: AppSpacing.xxl),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: _NarrativeColumn(profile: profile),
                    ),
                    const SizedBox(width: AppSpacing.xxl),
                    Expanded(
                      flex: 5,
                      child: _AboutVisualAndTimeline(
                        profile: profile,
                        assets: assets,
                        expExact: expExact,
                      ),
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _NarrativeColumn(profile: profile),
                    const SizedBox(height: AppSpacing.xl),
                    _AboutVisualAndTimeline(
                      profile: profile,
                      assets: assets,
                      expExact: expExact,
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.xxl),
              // Development philosophy cards
              Text(
                'DEVELOPMENT PHILOSOPHY',
                style: AppTypography.monoLabel(
                  color: AppColors.lightTextMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final int cols = constraints.maxWidth >= 960
                      ? 4
                      : constraints.maxWidth >= 600
                          ? 2
                          : 1;
                  const double spacing = 16;
                  final double cardWidth =
                      (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (int i = 0; i < profile.developmentPhilosophy.length; i++)
                        SizedBox(
                          width: cardWidth,
                          child: _PhilosophyCard(
                            index: '0${i + 1}',
                            text: profile.developmentPhilosophy[i],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NarrativeColumn extends StatelessWidget {
  const _NarrativeColumn({required this.profile});

  final ProfileData profile;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < profile.aboutParagraphs.length; i++) ...[
          Text(
            profile.aboutParagraphs[i],
            style: AppTypography.bodyLarge().copyWith(
              fontSize: 16.5,
              color: i == 0
                  ? AppColors.lightTextPrimary
                  : AppColors.lightTextSecondary,
              fontWeight: i == 0 ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
          if (i < profile.aboutParagraphs.length - 1)
            const SizedBox(height: AppSpacing.md),
        ],
        const SizedBox(height: AppSpacing.xl),
        Text(
          'TECHNICAL INTERESTS',
          style: AppTypography.monoLabel(color: AppColors.lightTextMuted),
        ),
        const SizedBox(height: AppSpacing.sm + 2),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final String interest in profile.technicalInterests)
              TagPill(
                label: interest,
                backgroundColor: AppColors.lightBgAlt,
                borderColor: AppColors.lightBorder,
                textColor: AppColors.lightTextPrimary,
              ),
          ],
        ),
      ],
    );
  }
}

class _AboutVisualAndTimeline extends StatelessWidget {
  const _AboutVisualAndTimeline({
    required this.profile,
    required this.assets,
    required this.expExact,
  });

  final ProfileData profile;
  final AssetAvailabilityService assets;
  final String expExact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: PortfolioImage(
            assets: assets,
            assetPath: profile.aboutImageAssetPath,
            title: 'Optional Workspace / Studio Photo',
            expectedFilename: profile.aboutImageAssetPath.split('/').last,
            recommendedDimensions: '1600 × 900 px',
            categoryLabel: 'About · Optional',
            wireframeKind: 'editorial_web',
            aspectRatio: 16 / 9,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.lightBgAlt,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.lightBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Text(
                    'CAREER TIMELINE',
                    style: AppTypography.monoLabel(
                      color: AppColors.lightTextMuted,
                    ),
                  ),
                  TagPill(
                    label: expExact,
                    mono: true,
                    compact: true,
                    backgroundColor:
                        AppColors.electricBlue.withValues(alpha: 0.08),
                    borderColor:
                        AppColors.electricBlue.withValues(alpha: 0.25),
                    textColor: AppColors.electricBlue,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              for (int i = 0; i < profile.careerTimeline.length; i++)
                _TimelineRow(
                  milestone: profile.careerTimeline[i],
                  isLast: i == profile.careerTimeline.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.milestone, required this.isLast});

  final CareerMilestone milestone;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 5),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.accentGradient,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.electricBlue.withValues(alpha: 0.35),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1.5,
                    color: AppColors.lightBorderStrong,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    milestone.period,
                    style: AppTypography.monoLabel(
                      color: AppColors.electricBlue,
                      size: 11,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    milestone.title,
                    style: AppTypography.label().copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    milestone.description,
                    style: AppTypography.bodySmall(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhilosophyCard extends StatelessWidget {
  const _PhilosophyCard({required this.index, required this.text});

  final String index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.lightBgAlt,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            index,
            style: AppTypography.monoLabel(
              color: AppColors.electricBlue,
              size: 12,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            text,
            style: AppTypography.body(size: 14.5).copyWith(
              color: AppColors.lightTextPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
