import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum PortfolioButtonVariant { primary, darkOutline, lightOutline, darkSolid }

/// Premium interactive button with hover elevation, accessible 44px touch target
/// ergonomics, and a crisp high-contrast keyboard focus ring.
class PortfolioButton extends StatefulWidget {
  const PortfolioButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = PortfolioButtonVariant.primary,
    this.compact = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final PortfolioButtonVariant variant;
  final bool compact;

  @override
  State<PortfolioButton> createState() => _PortfolioButtonState();
}

class _PortfolioButtonState extends State<PortfolioButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool isPrimary = widget.variant == PortfolioButtonVariant.primary;
    final bool isDarkOutline =
        widget.variant == PortfolioButtonVariant.darkOutline;
    final bool isDarkSolid = widget.variant == PortfolioButtonVariant.darkSolid;
    final bool isDarkSurface = isPrimary || isDarkOutline || isDarkSolid;

    final Color fg = switch (widget.variant) {
      PortfolioButtonVariant.primary => Colors.white,
      PortfolioButtonVariant.darkSolid => Colors.white,
      PortfolioButtonVariant.darkOutline => AppColors.darkTextPrimary,
      PortfolioButtonVariant.lightOutline => AppColors.lightTextPrimary,
    };

    final Color focusColor =
        isDarkSurface ? AppColors.focusRingDark : AppColors.focusRingLight;

    final BoxDecoration decoration = switch (widget.variant) {
      PortfolioButtonVariant.primary => BoxDecoration(
          gradient: AppColors.accentGradient,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          boxShadow: [
            BoxShadow(
              color: AppColors.electricBlue.withValues(
                alpha: _hovered ? 0.42 : 0.26,
              ),
              blurRadius: _hovered ? 22 : 14,
              offset: Offset(0, _hovered ? 8 : 5),
            ),
          ],
        ),
      PortfolioButtonVariant.darkSolid => BoxDecoration(
          color: _hovered ? AppColors.darkSurfaceElevated : AppColors.darkBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _hovered ? 0.22 : 0.12),
              blurRadius: _hovered ? 18 : 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
      PortfolioButtonVariant.darkOutline => BoxDecoration(
          color: Colors.white.withValues(alpha: _hovered ? 0.11 : 0.05),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: Colors.white.withValues(alpha: _hovered ? 0.34 : 0.18),
          ),
        ),
      PortfolioButtonVariant.lightOutline => BoxDecoration(
          color: _hovered ? AppColors.lightBgMuted : Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: _hovered
                ? AppColors.lightBorderStrong
                : AppColors.lightBorder,
          ),
        ),
    };

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd + 3),
          border: Border.all(
            color: _focused ? focusColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: AnimatedContainer(
          duration: AppDurations.fast,
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _hovered ? -1.5 : 0, 0),
          decoration: decoration,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: InkWell(
              onTap: widget.onPressed,
              onFocusChange: (focused) => setState(() => _focused = focused),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              splashColor: isDarkSurface
                  ? Colors.white.withValues(alpha: 0.14)
                  : AppColors.electricBlue.withValues(alpha: 0.08),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: widget.compact ? 40 : 44,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.compact ? 14 : 20,
                    vertical: widget.compact ? 8 : 11,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          size: widget.compact ? 15 : 17,
                          color: fg,
                        ),
                        SizedBox(width: widget.compact ? 7 : 9),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.label(color: fg).copyWith(
                            fontSize: widget.compact ? 13 : 14,
                          ),
                        ),
                      ),
                      if (widget.trailingIcon != null) ...[
                        const SizedBox(width: 7),
                        AnimatedSlide(
                          offset: Offset(_hovered ? 0.18 : 0, 0),
                          duration: AppDurations.fast,
                          child: Icon(
                            widget.trailingIcon,
                            size: widget.compact ? 15 : 17,
                            color: fg,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
