import 'package:flutter/material.dart';

import '../../core/constants/app_breakpoints.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/external_link_helper.dart';
import '../../data/models/profile_data.dart';

/// Clean dark-anchored footer completing the Hybrid Premium rhythm.
class AppFooter extends StatelessWidget {
  const AppFooter({
    super.key,
    required this.profile,
    this.onNavigateTop,
  });

  final ProfileData profile;
  final VoidCallback? onNavigateTop;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final int year = DateTime.now().year;

    return Container(
      width: double.infinity,
      color: AppColors.darkBg,
      padding: EdgeInsets.symmetric(
        horizontal: AppBreakpoints.horizontalPadding(width),
        vertical: AppSpacing.xl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppBreakpoints.maxContentWidth),
          child: Column(
            children: [
              const Divider(color: AppColors.darkBorder, height: 1),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: AppSpacing.md,
                spacing: AppSpacing.lg,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: AppColors.accentGradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          profile.initials,
                          style: AppTypography.monoLabel(
                            dark: true,
                            color: Colors.white,
                            size: 11,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          '© $year ${profile.fullName}. Built with Flutter Web.',
                          style: AppTypography.bodySmall(dark: true),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _FooterLink(
                        label: 'GitHub',
                        onTap: () => ExternalLinkHelper.openUrl(profile.githubUrl),
                      ),
                      _FooterLink(
                        label: 'LinkedIn',
                        onTap: () => ExternalLinkHelper.openUrl(profile.linkedinUrl),
                      ),
                      _FooterLink(
                        label: 'Email',
                        onTap: () => ExternalLinkHelper.openEmail(
                          address: profile.email,
                          subject: 'Hello ${profile.fullName}',
                        ),
                      ),
                      if (onNavigateTop != null)
                        _FooterLink(
                          label: 'Back to top ↑',
                          onTap: onNavigateTop!,
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Text(
          label,
          style: AppTypography.bodySmall(dark: true).copyWith(
            color: AppColors.darkTextSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
