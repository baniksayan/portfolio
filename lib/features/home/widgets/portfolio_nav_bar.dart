import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/section_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/external_link_helper.dart';
import '../../../core/widgets/scroll_progress_bar.dart';
import '../../../data/models/profile_data.dart';
import '../../../shared/widgets/primary_button.dart';

/// Persistent theme-aware navigation bar that transitions smoothly from dark
/// translucent glass over the hero to crisp white frosted surface over content.
class PortfolioNavBar extends StatelessWidget {
  const PortfolioNavBar({
    super.key,
    required this.profile,
    required this.activeSection,
    required this.overDarkHero,
    required this.scrollProgress,
    required this.onSelectSection,
    required this.onDownloadResume,
  });

  final ProfileData profile;
  final PortfolioSectionId activeSection;
  final bool overDarkHero;
  final double scrollProgress;
  final ValueChanged<PortfolioSectionId> onSelectSection;
  final VoidCallback onDownloadResume;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool isDesktopNav = width >= AppBreakpoints.navDesktop;
    final bool isDark = overDarkHero;

    final Color bgColor = isDark
        ? AppColors.darkBg.withValues(alpha: scrollProgress > 0.01 ? 0.84 : 0.56)
        : Colors.white.withValues(alpha: 0.90);
    final Color borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : AppColors.lightBorder;
    final Color textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: AnimatedContainer(
          duration: AppDurations.fast,
          height: AppSpacing.navBarHeight,
          decoration: BoxDecoration(
            color: bgColor,
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: Stack(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppBreakpoints.maxContentWidth + 140,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppBreakpoints.horizontalPadding(width),
                    ),
                    child: Row(
                      children: [
                        // Brand mark
                        Semantics(
                          button: true,
                          label: '${profile.fullName} — Home',
                          child: InkWell(
                            onTap: () => onSelectSection(PortfolioSectionId.home),
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      gradient: AppColors.accentGradient,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      profile.initials,
                                      style: AppTypography.monoLabel(
                                        dark: true,
                                        color: Colors.white,
                                        size: 13,
                                      ).copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    profile.fullName,
                                    style: AppTypography.cardTitle(
                                      dark: isDark,
                                      size: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        if (isDesktopNav) ...[
                          // Horizontal desktop section links (zoom- and font-scale-safe)
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (final PortfolioSectionId section
                                        in PortfolioSectionId.values)
                                      _NavLinkItem(
                                        label: section.label,
                                        isActive: activeSection == section,
                                        dark: isDark,
                                        onTap: () => onSelectSection(section),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _NavIconAction(
                            icon: Icons.code_rounded,
                            tooltip: 'GitHub',
                            dark: isDark,
                            onPressed: () =>
                                ExternalLinkHelper.openUrl(profile.githubUrl),
                          ),
                          const SizedBox(width: 2),
                          _NavIconAction(
                            icon: Icons.work_outline_rounded,
                            tooltip: 'LinkedIn',
                            dark: isDark,
                            onPressed: () =>
                                ExternalLinkHelper.openUrl(profile.linkedinUrl),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          PortfolioButton(
                            label: 'Resume',
                            icon: Icons.download_rounded,
                            compact: true,
                            variant: isDark
                                ? PortfolioButtonVariant.primary
                                : PortfolioButtonVariant.darkSolid,
                            onPressed: onDownloadResume,
                          ),
                        ] else ...[
                          const Spacer(),
                          IconButton(
                            tooltip: 'Download Resume',
                            onPressed: onDownloadResume,
                            icon: Icon(
                              Icons.download_rounded,
                              color: textColor,
                              size: 20,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Open navigation menu',
                            onPressed: () => _openMobileMenu(context),
                            icon: Icon(
                              Icons.menu_rounded,
                              color: textColor,
                              size: 24,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              // Reading progress hairline docked at the bottom edge
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ScrollProgressBar(progress: scrollProgress),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openMobileMenu(BuildContext context) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close navigation menu',
      barrierColor: Colors.black.withValues(alpha: 0.55),
      transitionDuration: AppDurations.normal,
      pageBuilder: (dialogContext, _, _) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            color: AppColors.darkBg,
            child: SafeArea(
              child: SizedBox(
                width: 310,
                height: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: AppColors.accentGradient,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text(
                              profile.initials,
                              style: AppTypography.monoLabel(
                                dark: true,
                                color: Colors.white,
                                size: 12,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              profile.fullName,
                              style: AppTypography.cardTitle(dark: true, size: 16),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.darkTextPrimary,
                            ),
                            tooltip: 'Close menu',
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: AppColors.darkBorder, height: 1),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        children: [
                          for (final PortfolioSectionId section
                              in PortfolioSectionId.values)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                selected: activeSection == section,
                                selectedTileColor:
                                    AppColors.electricBlue.withValues(alpha: 0.16),
                                title: Text(
                                  section.label,
                                  style: AppTypography.label(
                                    dark: true,
                                    color: activeSection == section
                                        ? AppColors.electricBlueLight
                                        : AppColors.darkTextPrimary,
                                  ),
                                ),
                                trailing: Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 13,
                                  color: activeSection == section
                                      ? AppColors.electricBlueLight
                                      : AppColors.darkTextMuted,
                                ),
                                onTap: () {
                                  Navigator.of(dialogContext).pop();
                                  onSelectSection(section);
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Divider(color: AppColors.darkBorder, height: 1),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PortfolioButton(
                            label: 'Download Resume',
                            icon: Icons.download_rounded,
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                              onDownloadResume();
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Expanded(
                                child: PortfolioButton(
                                  label: 'GitHub',
                                  icon: Icons.code_rounded,
                                  compact: true,
                                  variant: PortfolioButtonVariant.darkOutline,
                                  onPressed: () =>
                                      ExternalLinkHelper.openUrl(profile.githubUrl),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: PortfolioButton(
                                  label: 'LinkedIn',
                                  icon: Icons.work_outline_rounded,
                                  compact: true,
                                  variant: PortfolioButtonVariant.darkOutline,
                                  onPressed: () => ExternalLinkHelper.openUrl(
                                    profile.linkedinUrl,
                                  ),
                                ),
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
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final Animation<Offset> offset = Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
        return SlideTransition(position: offset, child: child);
      },
    );
  }
}

class _NavLinkItem extends StatefulWidget {
  const _NavLinkItem({
    required this.label,
    required this.isActive,
    required this.dark,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final bool dark;
  final VoidCallback onTap;

  @override
  State<_NavLinkItem> createState() => _NavLinkItemState();
}

class _NavLinkItemState extends State<_NavLinkItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final Color activeColor =
        widget.dark ? AppColors.electricBlueLight : AppColors.electricBlue;
    final Color baseColor =
        widget.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final Color hoverColor =
        widget.dark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: AppTypography.bodySmall(dark: widget.dark).copyWith(
                  fontSize: 13,
                  fontWeight:
                      widget.isActive ? FontWeight.w600 : FontWeight.w500,
                  color: widget.isActive
                      ? activeColor
                      : _hovered
                          ? hoverColor
                          : baseColor,
                ),
              ),
              const SizedBox(height: 3),
              AnimatedContainer(
                duration: AppDurations.fast,
                height: 2,
                width: widget.isActive ? 18 : (_hovered ? 10 : 0),
                decoration: BoxDecoration(
                  gradient: AppColors.accentGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIconAction extends StatelessWidget {
  const _NavIconAction({
    required this.icon,
    required this.tooltip,
    required this.dark,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool dark;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      icon: Icon(
        icon,
        size: 19,
        color: dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
      ),
    );
  }
}
