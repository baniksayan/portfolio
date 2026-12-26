import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/experience_calculator.dart';
import '../../../core/widgets/equal_height_grid.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/profile_data.dart';
import '../../../data/sources/asset_availability_service.dart';
import '../../../shared/widgets/tag_pill.dart';

/// Editorial light-mode About section presenting narrative, technical interests,
/// equal-height philosophy cards, career timeline, and an optional photo slot
/// (showing an intentional engineering snapshot card when no photo is bundled).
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
                title:
                    'Engineering thoughtful interfaces across every screen size.',
                subtitle:
                    'Combining Flutter architecture discipline with meticulous UI\u2060/\u2060UX implementation across mobile, tablet, and web products.',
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
                  return EqualHeightGrid(
                    maxColumns: cols,
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (int i = 0;
                          i < profile.developmentPhilosophy.length;
                          i++)
                        _PhilosophyCard(
                          index: '0${i + 1}',
                          text: profile.developmentPhilosophy[i],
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
    final bool hasAboutPhoto = assets.exists(profile.aboutImageAssetPath);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasAboutPhoto)
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              child: Image.asset(
                profile.aboutImageAssetPath,
                fit: BoxFit.cover,
                semanticLabel: '${profile.fullName} workspace',
              ),
            ),
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              gradient: AppColors.darkHeroGradient,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.darkBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AT A GLANCE',
                  style: AppTypography.monoLabel(
                    dark: true,
                    color: AppColors.electricBlueLight,
                    size: 11,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    _QuickFact(
                      icon: Icons.location_on_outlined,
                      label: 'Based in',
                      value: profile.location,
                    ),
                    const _QuickFact(
                      icon: Icons.devices_rounded,
                      label: 'Platforms',
                      value: 'Mobile · Tablet · Web · Desktop',
                    ),
                    const _QuickFact(
                      icon: Icons.layers_outlined,
                      label: 'Core Focus',
                      value: 'Flutter UI\u2060/\u2060UX & MVVM',
                    ),
                  ],
                ),
              ],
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
              SizedBox(
                width: double.infinity,
                child: Wrap(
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
                      textColor: AppColors.electricBlueStrong,
                    ),
                  ],
                ),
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

class _QuickFact extends StatelessWidget {
  const _QuickFact({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 17, color: AppColors.electricBlueLight),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTypography.monoLabel(
                  dark: true,
                  color: AppColors.darkTextMuted,
                  size: 10,
                ),
              ),
              Text(
                value,
                style: AppTypography.label(
                  dark: true,
                  color: AppColors.darkTextPrimary,
                ).copyWith(fontSize: 13.5),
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
                      color: AppColors.electricBlueStrong,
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
              color: AppColors.electricBlueStrong,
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
