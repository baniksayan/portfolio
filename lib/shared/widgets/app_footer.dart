import 'package:flutter/material.dart';

import '../../core/constants/app_breakpoints.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/external_link_helper.dart';
import '../../data/models/profile_data.dart';
import 'brand_logo_mark.dart';

/// Clean dark-anchored footer with full-width left/right alignment and
/// accessible semantic links.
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
          constraints:
              const BoxConstraints(maxWidth: AppBreakpoints.maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Divider(color: AppColors.darkBorder, height: 1),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: AppSpacing.md,
                  spacing: AppSpacing.lg,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const BrandLogoMark.appIcon(size: 32),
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
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _FooterLink(
                          label: 'GitHub',
                          isExternalLink: true,
                          onTap: () =>
                              ExternalLinkHelper.openUrl(profile.githubUrl),
                        ),
                        _FooterLink(
                          label: 'LinkedIn',
                          isExternalLink: true,
                          onTap: () =>
                              ExternalLinkHelper.openUrl(profile.linkedinUrl),
                        ),
                        _FooterLink(
                          label: 'Email',
                          isExternalLink: true,
                          onTap: () => ExternalLinkHelper.openEmail(
                            address: profile.email,
                            subject: 'Hello ${profile.fullName}',
                          ),
                        ),
                        if (onNavigateTop != null)
                          _FooterLink(
                            label: 'Back to top ↑',
                            isExternalLink: false,
                            onTap: onNavigateTop!,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatefulWidget {
  const _FooterLink({
    required this.label,
    required this.isExternalLink,
    required this.onTap,
  });

  final String label;
  final bool isExternalLink;
  final VoidCallback onTap;

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: widget.isExternalLink,
      button: !widget.isExternalLink,
      child: InkWell(
        onTap: widget.onTap,
        onFocusChange: (focused) => setState(() => _focused = focused),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _focused ? AppColors.focusRingDark : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Text(
            widget.label,
            style: AppTypography.bodySmall(dark: true).copyWith(
              color: AppColors.darkTextSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
