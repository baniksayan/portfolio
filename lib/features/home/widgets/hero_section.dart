import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/experience_calculator.dart';
import '../../../core/utils/external_link_helper.dart';
import '../../../core/widgets/animated_section_reveal.dart';
import '../../../data/models/profile_data.dart';
import '../../../data/sources/asset_availability_service.dart';
import '../../../shared/widgets/primary_button.dart';
import 'animated_role_text.dart';
import 'hero_visual_composition.dart';

/// Signature dark obsidian opening section delivering immediate authority,
/// role clarity, primary CTAs, and an optional portrait composition.
class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.profile,
    required this.assets,
    required this.onExploreWork,
    required this.onDownloadResume,
    required this.onGetInTouch,
  });

  final ProfileData profile;
  final AssetAvailabilityService assets;
  final VoidCallback onExploreWork;
  final VoidCallback onDownloadResume;
  final VoidCallback onGetInTouch;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double width = size.width;
    final bool wide = width >= 980;
    final String expShort =
        ExperienceCalculator.formatShort(profile.experienceStartDate);
    final String expLabel =
        ExperienceCalculator.formatLabel(profile.experienceStartDate);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppColors.darkHeroGradient),
      child: Stack(
        children: [
          // Restrained ambient radial light (cached in its own GPU layer)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _HeroBackdropPainter()),
              ),
            ),
          ),
          // Foreground content
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxContentWidth,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppBreakpoints.horizontalPadding(width),
                  AppSpacing.navBarHeight + (wide ? 64 : 40),
                  AppBreakpoints.horizontalPadding(width),
                  wide ? 96 : 64,
                ),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 7,
                            child: _HeroCopy(
                              profile: profile,
                              experienceLabel: expLabel,
                              viewportWidth: width,
                              onExploreWork: onExploreWork,
                              onDownloadResume: onDownloadResume,
                              onGetInTouch: onGetInTouch,
                            ),
                          ),
                          const SizedBox(width: 56),
                          Expanded(
                            flex: 5,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: AnimatedSectionReveal(
                                delay: const Duration(milliseconds: 140),
                                offsetY: 22,
                                child: HeroVisualComposition(
                                  profile: profile,
                                  assets: assets,
                                  experienceBadge: '$expShort experience',
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _HeroCopy(
                            profile: profile,
                            experienceLabel: expLabel,
                            viewportWidth: width,
                            onExploreWork: onExploreWork,
                            onDownloadResume: onDownloadResume,
                            onGetInTouch: onGetInTouch,
                          ),
                          const SizedBox(height: 48),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: HeroVisualComposition(
                                profile: profile,
                                assets: assets,
                                experienceBadge: '$expShort experience',
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.profile,
    required this.experienceLabel,
    required this.viewportWidth,
    required this.onExploreWork,
    required this.onDownloadResume,
    required this.onGetInTouch,
  });

  final ProfileData profile;
  final String experienceLabel;
  final double viewportWidth;
  final VoidCallback onExploreWork;
  final VoidCallback onDownloadResume;
  final VoidCallback onGetInTouch;

  @override
  Widget build(BuildContext context) {
    return AnimatedSectionReveal(
      offsetY: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status & location meta bar
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.electricBlue.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  border: Border.all(
                    color: AppColors.electricBlueLight.withValues(alpha: 0.30),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF34D399),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '$experienceLabel Experience · Since Jun 2025',
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.monoLabel(
                          dark: true,
                          color: AppColors.darkTextPrimary,
                          size: 11,
                        ).copyWith(letterSpacing: 0.3),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13.5,
                      color: AppColors.darkTextMuted,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        profile.location,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall(dark: true).copyWith(
                          fontSize: 12,
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AnimatedRoleText(
            roles: profile.animatedRoles,
            fontSize: viewportWidth >= 600 ? 15 : 13.5,
          ),
          const SizedBox(height: AppSpacing.sm),
          // Expressive hero display headline
          Text(
            profile.heroHeadline,
            style: AppTypography.heroDisplay(viewportWidth),
          ),
          const SizedBox(height: AppSpacing.md + 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              profile.heroSubtitle,
              style: AppTypography.bodyLarge(dark: true).copyWith(
                fontSize: viewportWidth >= 600 ? 18 : 16,
                color: AppColors.darkTextSecondary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          // Primary CTAs
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              PortfolioButton(
                label: 'Explore My Work',
                trailingIcon: Icons.arrow_downward_rounded,
                onPressed: onExploreWork,
              ),
              PortfolioButton(
                label: 'Download Resume',
                icon: Icons.download_rounded,
                variant: PortfolioButtonVariant.darkOutline,
                onPressed: onDownloadResume,
              ),
              PortfolioButton(
                label: 'Get In Touch',
                icon: Icons.mail_outline_rounded,
                variant: PortfolioButtonVariant.darkOutline,
                onPressed: onGetInTouch,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          // Social & email strip
          Wrap(
            spacing: 20,
            runSpacing: 10,
            children: [
              _HeroSocialLink(
                icon: Icons.code_rounded,
                label: 'GitHub',
                onTap: () => ExternalLinkHelper.openUrl(profile.githubUrl),
              ),
              _HeroSocialLink(
                icon: Icons.work_outline_rounded,
                label: 'LinkedIn',
                onTap: () => ExternalLinkHelper.openUrl(profile.linkedinUrl),
              ),
              _HeroSocialLink(
                icon: Icons.alternate_email_rounded,
                label: profile.email,
                onTap: () => ExternalLinkHelper.openEmail(
                  address: profile.email,
                  subject: 'Hello ${profile.fullName}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroSocialLink extends StatefulWidget {
  const _HeroSocialLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  State<_HeroSocialLink> createState() => _HeroSocialLinkState();
}

class _HeroSocialLinkState extends State<_HeroSocialLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final Color color =
        _hovered ? Colors.white : AppColors.darkTextMuted;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 16, color: color),
              const SizedBox(width: 7),
              Text(
                widget.label,
                style: AppTypography.bodySmall(dark: true).copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Subtle electric blue radial bloom (top right)
    final Paint bloomRight = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.electricBlue.withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.82, size.height * 0.28),
          radius: size.width * 0.42,
        ),
      );
    canvas.drawRect(Offset.zero & size, bloomRight);

    // Subtle indigo haze (bottom left)
    final Paint bloomLeft = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.indigo.withValues(alpha: 0.12),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.15, size.height * 0.85),
          radius: size.width * 0.35,
        ),
      );
    canvas.drawRect(Offset.zero & size, bloomLeft);

    // Minimalist dot matrix
    final Paint dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045);
    const double gap = 36;
    for (double x = gap / 2; x < size.width; x += gap) {
      for (double y = gap / 2; y < size.height; y += gap) {
        canvas.drawCircle(Offset(x, y), 1.0, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
