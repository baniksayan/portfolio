import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Clean architectural wireframe placeholder displayed while a real product
/// screenshot or certificate scan has not yet been uploaded into the bundle.
///
/// Visitor-facing builds intentionally hide internal repository file paths and
/// upload instructions (shown only in `kDebugMode`).
class AssetPlaceholderCard extends StatelessWidget {
  const AssetPlaceholderCard({
    super.key,
    required this.title,
    required this.assetPath,
    required this.expectedFilename,
    required this.recommendedDimensions,
    this.categoryLabel,
    this.wireframeKind = 'dashboard',
    this.dark = false,
    this.compact = false,
    this.accentColor = AppColors.electricBlue,
    this.aspectRatio,
    this.showMetadataFooter = true,
  });

  final String title;
  final String assetPath;
  final String expectedFilename;
  final String recommendedDimensions;
  final String? categoryLabel;
  final String wireframeKind;
  final bool dark;
  final bool compact;
  final Color accentColor;
  final double? aspectRatio;
  final bool showMetadataFooter;

  @override
  Widget build(BuildContext context) {
    final Color bg = dark ? const Color(0xFF0E1525) : const Color(0xFFF3F6FB);
    final Color border = dark ? AppColors.darkBorder : AppColors.lightBorder;
    final Color textPrimary =
        dark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color textMuted =
        dark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final Color safeAccent = AppColors.readableAccent(accentColor, dark: dark);

    final String ratioText =
        aspectRatio == null ? '' : _formatRatio(aspectRatio!);

    final Widget cardBody = DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Tailored blueprint schematic (cached on GPU)
            RepaintBoundary(
              child: CustomPaint(
                painter: _BlueprintWireframePainter(
                  kind: wireframeKind,
                  dark: dark,
                  accent: safeAccent,
                ),
              ),
            ),
            if (showMetadataFooter)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        bg.withValues(alpha: 0.25),
                        bg.withValues(alpha: 0.94),
                      ],
                      stops: const [0.0, 0.48, 1.0],
                    ),
                  ),
                ),
              ),
            if (categoryLabel != null && categoryLabel!.isNotEmpty)
              Positioned(
                top: compact ? 8 : 12,
                left: compact ? 8 : 12,
                right: compact ? 8 : 12,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 7 : 9,
                      vertical: compact ? 3 : 4,
                    ),
                    decoration: BoxDecoration(
                      color: (dark ? AppColors.darkBg : Colors.white)
                          .withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: safeAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            categoryLabel!.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.monoLabel(
                              dark: dark,
                              color: textPrimary,
                              size: compact ? 8.5 : 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (showMetadataFooter)
              Positioned(
                left: compact ? 8 : 14,
                right: compact ? 8 : 14,
                bottom: compact ? 9 : 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title.isNotEmpty)
                      Text(
                        title,
                        maxLines: compact ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label(
                          dark: dark,
                          color: textPrimary,
                        ).copyWith(
                          fontSize: compact ? 11.5 : 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      kDebugMode
                          ? expectedFilename
                          : (compact && (aspectRatio ?? 1.0) < 0.85
                              ? (ratioText.isNotEmpty ? ratioText : 'Preview')
                              : (ratioText.isNotEmpty
                                  ? (compact
                                      ? 'Preview · $ratioText'
                                      : 'Preview coming soon · $ratioText')
                                  : (compact
                                      ? 'Preview'
                                      : 'Preview coming soon'))),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.monoLabel(
                        dark: dark,
                        color: kDebugMode ? safeAccent : textMuted,
                        size: compact ? 9 : 10.5,
                      ).copyWith(letterSpacing: 0.2),
                    ),
                    if (!compact && kDebugMode) ...[
                      const SizedBox(height: 3),
                      Text(
                        '$ratioText · $recommendedDimensions',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall(dark: dark).copyWith(
                          color: textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );

    if (kDebugMode) {
      return Tooltip(
        message: 'Debug slot: $assetPath ($recommendedDimensions)',
        child: cardBody,
      );
    }
    return ExcludeSemantics(child: cardBody);
  }

  static String _formatRatio(double ratio) {
    if ((ratio - 0.4615).abs() < 0.04) return '9:19.5';
    if ((ratio - 1.333).abs() < 0.06) return '4:3';
    if ((ratio - 1.6).abs() < 0.06) return '16:10';
    if ((ratio - 1.778).abs() < 0.06) return '16:9';
    if ((ratio - 0.8).abs() < 0.05) return '4:5';
    if ((ratio - 1.0).abs() < 0.05) return '1:1';
    return '${ratio.toStringAsFixed(2)}:1';
  }
}

class _BlueprintWireframePainter extends CustomPainter {
  _BlueprintWireframePainter({
    required this.kind,
    required this.dark,
    required this.accent,
  });

  final String kind;
  final bool dark;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint gridPaint = Paint()
      ..color = (dark ? Colors.white : const Color(0xFF0F172A))
          .withValues(alpha: dark ? 0.04 : 0.045)
      ..strokeWidth = 1;

    const double step = 22;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final Paint blockFill = Paint()
      ..color = (dark ? Colors.white : const Color(0xFF0F172A))
          .withValues(alpha: dark ? 0.055 : 0.05);
    final Paint accentFill =
        Paint()..color = accent.withValues(alpha: dark ? 0.24 : 0.14);
    final Paint strokePaint = Paint()
      ..color = accent.withValues(alpha: dark ? 0.42 : 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final double padX = size.width * 0.1;
    final double padTop = size.height * 0.2;
    final double w = size.width - padX * 2;
    final double h = size.height * 0.46;

    void rrect(double x, double y, double rw, double rh, Paint paint, [double r = 6]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, rw, rh), Radius.circular(r)),
        paint,
      );
    }

    switch (kind) {
      case 'tablet_ops':
      case 'split_board':
        rrect(padX, padTop, w * 0.18, h, blockFill);
        rrect(padX + w * 0.22, padTop, w * 0.78, h * 0.16, accentFill);
        rrect(padX + w * 0.22, padTop + h * 0.24, w * 0.37, h * 0.76, blockFill);
        rrect(padX + w * 0.63, padTop + h * 0.24, w * 0.37, h * 0.35, blockFill);
        rrect(padX + w * 0.63, padTop + h * 0.65, w * 0.37, h * 0.35, accentFill);
      case 'pos_grid':
        for (int row = 0; row < 2; row++) {
          for (int col = 0; col < 3; col++) {
            final double cw = (w * 0.68 - 16) / 3;
            final double ch = (h - 10) / 2;
            final bool highlight = (row == 0 && col == 1) || (row == 1 && col == 2);
            rrect(
              padX + col * (cw + 8),
              padTop + row * (ch + 10),
              cw,
              ch,
              highlight ? accentFill : blockFill,
              8,
            );
          }
        }
        rrect(padX + w * 0.74, padTop, w * 0.26, h, blockFill);
        rrect(padX + w * 0.77, padTop + h * 0.72, w * 0.20, h * 0.18, accentFill);
      case 'kds_board':
        for (int col = 0; col < 4; col++) {
          final double cw = (w - 18) / 4;
          rrect(padX + col * (cw + 6), padTop, cw, h * 0.2, accentFill, 5);
          rrect(padX + col * (cw + 6), padTop + h * 0.24, cw, h * (col.isEven ? 0.68 : 0.48), blockFill, 5);
        }
      case 'calendar':
      case 'calendar_wide':
        rrect(padX, padTop, w, h * 0.16, accentFill);
        for (int i = 0; i < 4; i++) {
          final double y = padTop + h * (0.24 + i * 0.19);
          rrect(padX, y, w * 0.16, h * 0.12, blockFill, 4);
          rrect(padX + w * 0.22 + (i.isOdd ? w * 0.12 : 0), y, w * 0.56, h * 0.12, i == 1 ? accentFill : blockFill, 4);
        }
      case 'map_split':
        rrect(padX, padTop, w * 0.62, h, blockFill);
        final Path route = Path()
          ..moveTo(padX + w * 0.12, padTop + h * 0.72)
          ..quadraticBezierTo(padX + w * 0.28, padTop + h * 0.18, padX + w * 0.44, padTop + h * 0.56)
          ..quadraticBezierTo(padX + w * 0.5, padTop + h * 0.7, padX + w * 0.54, padTop + h * 0.28);
        canvas.drawPath(route, strokePaint..strokeWidth = 2);
        for (int i = 0; i < 3; i++) {
          rrect(padX + w * 0.67, padTop + i * (h * 0.34), w * 0.33, h * 0.27, i == 0 ? accentFill : blockFill);
        }
      case 'scanner':
        rrect(padX + w * 0.14, padTop + h * 0.12, w * 0.72, h * 0.68, blockFill, 10);
        canvas.drawLine(
          Offset(padX + w * 0.18, padTop + h * 0.46),
          Offset(padX + w * 0.82, padTop + h * 0.46),
          strokePaint..strokeWidth = 2,
        );
        final Rect ret = Rect.fromLTWH(padX + w * 0.26, padTop + h * 0.24, w * 0.48, h * 0.44);
        canvas.drawRect(ret, strokePaint..strokeWidth = 1.2);
      case 'editorial_web':
        rrect(padX, padTop, w, h * 0.1, blockFill, 3);
        rrect(padX, padTop + h * 0.2, w * 0.52, h * 0.48, accentFill, 6);
        rrect(padX + w * 0.58, padTop + h * 0.2, w * 0.42, h * 0.18, blockFill, 4);
        rrect(padX + w * 0.58, padTop + h * 0.44, w * 0.32, h * 0.1, blockFill, 3);
        rrect(padX + w * 0.58, padTop + h * 0.6, w * 0.22, h * 0.14, accentFill, 4);
      case 'store_grid':
        for (int row = 0; row < 2; row++) {
          for (int col = 0; col < 2; col++) {
            final double cw = (w - 10) / 2;
            final double ch = (h - 10) / 2;
            rrect(padX + col * (cw + 10), padTop + row * (ch + 10), cw, ch, row == 0 && col == 0 ? accentFill : blockFill, 8);
          }
        }
      case 'certificate':
        rrect(padX, padTop, w, h, blockFill, 8);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(padX + 6, padTop + 6, w - 12, h - 12),
            const Radius.circular(6),
          ),
          strokePaint,
        );
        canvas.drawCircle(
          Offset(padX + w * 0.82, padTop + h * 0.72),
          h * 0.13,
          accentFill,
        );
      case 'table_wide':
        rrect(padX, padTop, w, h * 0.15, accentFill, 4);
        for (int i = 0; i < 4; i++) {
          rrect(padX, padTop + h * (0.23 + i * 0.19), w, h * 0.13, blockFill, 4);
        }
      case 'auth':
      case 'profile':
        final double cx = size.width / 2;
        canvas.drawCircle(Offset(cx, padTop + h * 0.22), h * 0.16, accentFill);
        rrect(padX + w * 0.12, padTop + h * 0.48, w * 0.76, h * 0.14, blockFill, 6);
        rrect(padX + w * 0.12, padTop + h * 0.68, w * 0.76, h * 0.14, blockFill, 6);
        rrect(padX + w * 0.22, padTop + h * 0.88, w * 0.56, h * 0.16, accentFill, 8);
      case 'checklist':
      case 'list_detail':
        for (int i = 0; i < 4; i++) {
          final double y = padTop + i * (h * 0.25);
          rrect(padX, y, h * 0.14, h * 0.14, i == 0 ? accentFill : blockFill, 4);
          rrect(padX + h * 0.2, y + 2, w - h * 0.2, h * 0.1, blockFill, 4);
        }
      default:
        rrect(padX, padTop, w, h * 0.28, accentFill, 8);
        rrect(padX, padTop + h * 0.36, (w - 8) / 2, h * 0.24, blockFill, 8);
        rrect(padX + (w + 8) / 2, padTop + h * 0.36, (w - 8) / 2, h * 0.24, blockFill, 8);
        rrect(padX, padTop + h * 0.68, w, h * 0.14, blockFill, 6);
        rrect(padX, padTop + h * 0.87, w * 0.72, h * 0.12, blockFill, 6);
    }
  }

  @override
  bool shouldRepaint(covariant _BlueprintWireframePainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.dark != dark ||
        oldDelegate.accent != accent;
  }
}
