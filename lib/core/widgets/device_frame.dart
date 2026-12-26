import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Optional minimalist hardware frame that preserves the child's authentic
/// aspect ratio (`mobile`, `tablet`, `web`, `desktop`, `kds`).
class DeviceFrame extends StatelessWidget {
  const DeviceFrame({
    super.key,
    required this.deviceType,
    required this.aspectRatio,
    required this.child,
    this.showFrame = true,
  });

  final String deviceType;
  final double aspectRatio;
  final Widget child;
  final bool showFrame;

  @override
  Widget build(BuildContext context) {
    final Widget content = AspectRatio(
      aspectRatio: aspectRatio,
      child: child,
    );

    if (!showFrame) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: content,
      );
    }

    switch (deviceType) {
      case 'mobile':
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFF334155), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF334155),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Flexible(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: content,
                ),
              ),
            ],
          ),
        );
      case 'tablet':
      case 'kds':
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF334155), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: content,
          ),
        );
      case 'web':
      case 'desktop':
      default:
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.lightBorderStrong),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    border: Border(
                      bottom: BorderSide(color: AppColors.lightBorder),
                    ),
                  ),
                  child: Row(
                    children: [
                      _dot(const Color(0xFFCBD5E1)),
                      const SizedBox(width: 6),
                      _dot(const Color(0xFFCBD5E1)),
                      const SizedBox(width: 6),
                      _dot(const Color(0xFFCBD5E1)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: AppColors.lightBorder),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(child: content),
              ],
            ),
          ),
        );
    }
  }

  static Widget _dot(Color color) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
