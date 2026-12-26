import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Displays Sayan Banik's custom SB brand logos optimized for crisp Retina
/// rendering across dark and light surfaces.
abstract final class BrandLogoPaths {
  static const String appIcon = 'assets/icons/sb_app_icon.png';
  static const String transparent = 'assets/icons/sb_logo_transparent.png';
  static const String vectorSvg = 'assets/icons/sayan_banik_sb_logo.svg';
}

class BrandLogoMark extends StatelessWidget {
  const BrandLogoMark.appIcon({
    super.key,
    this.size = 36,
    this.borderRadius,
  })  : _isTransparent = false,
        width = size,
        height = size;

  const BrandLogoMark.transparent({
    super.key,
    this.width,
    this.height = 110,
  })  : _isTransparent = true,
        size = null,
        borderRadius = null;

  final bool _isTransparent;
  final double? size;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    if (_isTransparent) {
      return Image.asset(
        BrandLogoPaths.transparent,
        width: width,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        semanticLabel: 'Sayan Banik SB monogram logo',
        errorBuilder: (context, _, _) => _fallbackMonogram(height ?? 64),
      );
    }

    final double resolvedSize = size ?? 36;
    final BorderRadius radius =
        borderRadius ?? BorderRadius.circular(resolvedSize * 0.27);
    return ClipRRect(
      borderRadius: radius,
      child: Image.asset(
        BrandLogoPaths.appIcon,
        width: resolvedSize,
        height: resolvedSize,
        cacheWidth: (resolvedSize * 3).round(),
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        semanticLabel: 'Sayan Banik SB logo icon',
        errorBuilder: (context, _, _) => _fallbackMonogram(resolvedSize),
      ),
    );
  }

  Widget _fallbackMonogram(double dim) {
    return Container(
      width: dim,
      height: dim,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppColors.accentGradient,
        borderRadius: BorderRadius.circular(dim * 0.27),
      ),
      child: Text(
        'SB',
        style: AppTypography.monoLabel(
          dark: true,
          color: Colors.white,
          size: dim * 0.34,
        ).copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
