import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/profile_data.dart';
import '../../../data/sources/asset_availability_service.dart';
import '../../../shared/widgets/brand_logo_mark.dart';

/// Reserved 4:5 portrait frame for the hero section.
///
/// Renders the user's real photograph when uploaded under `assets/images/profile/`.
/// Otherwise displays a bespoke sculptural monogram emblem (`SB`) so the hero
/// feels intentionally crafted without inventing or generating a fake portrait.
class HeroVisualComposition extends StatelessWidget {
  const HeroVisualComposition({
    super.key,
    required this.profile,
    required this.assets,
    required this.experienceBadge,
  });

  final ProfileData profile;
  final AssetAvailabilityService assets;
  final String experienceBadge;

  @override
  Widget build(BuildContext context) {
    final String? resolvedPortrait = assets.firstAvailable(<String>[
      profile.portraitAssetPath,
      ...profile.portraitFallbackPaths,
    ]);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Subtle offset architectural frame behind portrait
          Positioned(
            right: -12,
            bottom: -12,
            left: 16,
            top: 16,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                border: Border.all(
                  color: AppColors.electricBlue.withValues(alpha: 0.25),
                ),
              ),
            ),
          ),
          // Main 4:5 visual container
          AspectRatio(
            aspectRatio: 4 / 5,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF111827),
                    Color(0xFF0C1222),
                    Color(0xFF090D16),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.48),
                    blurRadius: 48,
                    offset: const Offset(0, 24),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl - 1),
                child: resolvedPortrait != null
                    ? Image.asset(
                        resolvedPortrait,
                        fit: BoxFit.cover,
                        semanticLabel: '${profile.fullName} portrait photograph',
                      )
                    : _MonogramPortraitEmblem(
                        fullName: profile.fullName,
                        portraitPath: profile.portraitAssetPath,
                      ),
              ),
            ),
          ),
          // Subtle top-left discipline readout
          const Positioned(
            top: 16,
            left: -14,
            child: _FloatingSpecPill(
              icon: Icons.devices_rounded,
              label: 'Mobile · Tablet · Web',
            ),
          ),
          // Subtle bottom-right live experience indicator
          Positioned(
            bottom: 24,
            right: -14,
            child: _FloatingSpecPill(
              icon: Icons.timeline_rounded,
              label: experienceBadge,
              accent: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonogramPortraitEmblem extends StatelessWidget {
  const _MonogramPortraitEmblem({
    required this.fullName,
    required this.portraitPath,
  });

  final String fullName;
  final String portraitPath;

  @override
  Widget build(BuildContext context) {
    final Widget body = Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: _OrbitalGridPainter())),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandLogoMark.transparent(width: 220, height: 152),
                const SizedBox(height: 18),
                Text(
                  fullName,
                  style: AppTypography.cardTitle(dark: true, size: 19),
                ),
                const SizedBox(height: 4),
                Text(
                  'FLUTTER · UI\u2060/\u2060UX ENGINEERING',
                  textAlign: TextAlign.center,
                  style: AppTypography.monoLabel(
                    dark: true,
                    color: AppColors.darkTextMuted,
                    size: 10.5,
                  ),
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Debug portrait slot: $portraitPath (4:5)',
                    textAlign: TextAlign.center,
                    style: AppTypography.monoLabel(
                      dark: true,
                      color: AppColors.darkTextMuted,
                      size: 9.5,
                    ).copyWith(letterSpacing: 0.3),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );

    if (kDebugMode) {
      return Tooltip(
        message: 'Debug portrait slot: $portraitPath (4:5, min 1200×1500 px)',
        child: body,
      );
    }
    return body;
  }
}

class _FloatingSpecPill extends StatelessWidget {
  const _FloatingSpecPill({
    required this.icon,
    required this.label,
    this.accent = false,
  });

  final IconData icon;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceElevated.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(
          color: accent
              ? AppColors.electricBlueLight.withValues(alpha: 0.36)
              : Colors.white.withValues(alpha: 0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: accent
                ? AppColors.electricBlueLight
                : AppColors.darkTextSecondary,
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: AppTypography.monoLabel(
              dark: true,
              color: AppColors.darkTextPrimary,
              size: 10.5,
            ).copyWith(letterSpacing: 0.3),
          ),
        ],
      ),
    );
  }
}

class _OrbitalGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height * 0.46);
    final Paint glow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.electricBlue.withValues(alpha: 0.16),
          AppColors.indigo.withValues(alpha: 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.72));
    canvas.drawCircle(center, size.width * 0.72, glow);

    final Paint ring = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, size.width * 0.32, ring);
    canvas.drawCircle(center, size.width * 0.48, ring);
    canvas.drawCircle(center, size.width * 0.64, ring);

    final Paint crosshair = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, center.dy), Offset(size.width, center.dy), crosshair);
    canvas.drawLine(Offset(center.dx, 0), Offset(center.dx, size.height), crosshair);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
