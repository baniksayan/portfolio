import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Compact pill label for technologies, platforms, categories, and statuses.
class TagPill extends StatelessWidget {
  const TagPill({
    super.key,
    required this.label,
    this.icon,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
    this.dark = false,
    this.mono = false,
    this.compact = false,
  });

  final String label;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;
  final bool dark;
  final bool mono;
  final bool compact;

  /// Styled semantic pill for project development statuses.
  factory TagPill.status(String status, {bool dark = false}) {
    final String lower = status.toLowerCase();
    if (dark) {
      final Color dot = lower.contains('ongoing')
          ? const Color(0xFF34D399)
          : lower.contains('progress')
              ? const Color(0xFFFBBF24)
              : lower.contains('complete')
                  ? AppColors.electricBlueLight
                  : AppColors.darkTextMuted;
      return TagPill(
        label: status,
        dark: true,
        backgroundColor: dot.withValues(alpha: 0.14),
        borderColor: dot.withValues(alpha: 0.35),
        textColor: dot,
      );
    }
    if (lower.contains('ongoing')) {
      return TagPill(
        label: status,
        backgroundColor: AppColors.statusOngoingBg,
        borderColor: AppColors.statusOngoingBorder,
        textColor: AppColors.statusOngoingText,
      );
    }
    if (lower.contains('progress')) {
      return TagPill(
        label: status,
        backgroundColor: AppColors.statusWipBg,
        borderColor: AppColors.statusWipBorder,
        textColor: AppColors.statusWipText,
      );
    }
    if (lower.contains('complete')) {
      return TagPill(
        label: status,
        backgroundColor: AppColors.statusCompletedBg,
        borderColor: AppColors.statusCompletedBorder,
        textColor: AppColors.statusCompletedText,
      );
    }
    return TagPill(
      label: status,
      backgroundColor: AppColors.statusArchivedBg,
      borderColor: AppColors.statusArchivedBorder,
      textColor: AppColors.statusArchivedText,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color bg = backgroundColor ??
        (dark ? Colors.white.withValues(alpha: 0.06) : AppColors.lightBgMuted);
    final Color border = borderColor ??
        (dark ? Colors.white.withValues(alpha: 0.14) : AppColors.lightBorder);
    final Color fg = textColor ??
        (dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 11,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 12 : 13.5, color: fg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: mono
                  ? AppTypography.monoLabel(
                      dark: dark,
                      color: fg,
                      size: compact ? 10 : 11,
                    ).copyWith(letterSpacing: 0.3)
                  : AppTypography.bodySmall(dark: dark).copyWith(
                      color: fg,
                      fontSize: compact ? 11.5 : 12.5,
                      fontWeight: FontWeight.w500,
                      height: 1.15,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
