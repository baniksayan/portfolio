import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Restrained 2px reading-progress indicator docked along the navigation bar.
class ScrollProgressBar extends StatelessWidget {
  const ScrollProgressBar({
    super.key,
    required this.progress,
  });

  /// Normalized scroll progress in `[0.0, 1.0]`.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final double clamped = progress.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        return Align(
          alignment: Alignment.centerLeft,
          child: Container(
            height: 2,
            width: constraints.maxWidth * clamped,
            decoration: const BoxDecoration(
              gradient: AppColors.accentGradientSubtle,
            ),
          ),
        );
      },
    );
  }
}
