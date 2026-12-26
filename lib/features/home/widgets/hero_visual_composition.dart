import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/profile_data.dart';
import '../../../data/sources/asset_availability_service.dart';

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
                        initials: profile.initials,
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
    required this.initials,
    required this.fullName,
    required this.portraitPath,
  });

  final String initials;
  final String fullName;
  final String portraitPath;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Optional portrait slot: $portraitPath (4:5, min 1200×1500 px)',
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _OrbitalGridPainter()),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.electricBlue.withValues(alpha: 0.28),
                        AppColors.indigo.withValues(alpha: 0.16),
                      ],
                    ),
                    border: Border.all(
                      color: AppColors.electricBlueLight.withValues(alpha: 0.42),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    initials,
                    style: AppTypography.heroDisplay(1200).copyWith(
                      fontSize: 40,
                      letterSpacing: -1,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  fullName,
                  style: AppTypography.cardTitle(dark: true, size: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  'FLUTTER · UI/UX ENGINEERING',
                  style: AppTypography.monoLabel(
                    dark: true,
                    color: AppColors.darkTextMuted,
                    size: 10.5,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Optional portrait slot · 4:5',
                  textAlign: TextAlign.center,
                  style: AppTypography.monoLabel(
                    dark: true,
                    color: AppColors.darkTextMuted.withValues(alpha: 0.72),
                    size: 9.5,
                  ).copyWith(letterSpacing: 0.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
