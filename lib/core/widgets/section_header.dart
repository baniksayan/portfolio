import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Editorial section heading with monospace eyebrow label, expressive title,
/// and optional supporting copy.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.dark = false,
    this.centered = false,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final bool dark;
  final bool centered;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final CrossAxisAlignment align =
        centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final TextAlign textAlign = centered ? TextAlign.center : TextAlign.start;

    final Widget textBlock = Column(
      crossAxisAlignment: align,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 18,
              height: 2,
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                eyebrow.toUpperCase(),
                style: AppTypography.monoLabel(dark: dark),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          header: true,
          headingLevel: 2,
          child: Text(
            title,
            textAlign: textAlign,
            style: AppTypography.sectionTitle(width, dark: dark),
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              subtitle!,
              textAlign: textAlign,
              style: AppTypography.bodyLarge(dark: dark).copyWith(fontSize: 16),
            ),
          ),
        ],
      ],
    );

    if (trailing == null || centered || width < 900) {
      return Column(
        crossAxisAlignment: align,
        children: [
          textBlock,
          if (trailing != null) ...[
            const SizedBox(height: AppSpacing.md),
            trailing!,
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: textBlock),
        const SizedBox(width: AppSpacing.lg),
        trailing!,
      ],
    );
  }
}
