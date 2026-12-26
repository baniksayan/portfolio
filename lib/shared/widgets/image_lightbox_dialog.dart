import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/portfolio_image.dart';
import '../../data/sources/asset_availability_service.dart';
import 'tag_pill.dart';

/// Unified item displayed inside [ImageLightboxDialog].
class LightboxMediaEntry {
  const LightboxMediaEntry({
    required this.title,
    required this.assetPath,
    required this.expectedFilename,
    required this.recommendedDimensions,
    required this.aspectRatio,
    this.subtitle,
    this.description = '',
    this.deviceType = 'mobile',
    this.orientation = 'portrait',
    this.wireframeKind = 'dashboard',
    this.isBeforeAfter = false,
    this.beforeAssetPath,
    this.afterAssetPath,
    this.beforeLabel = 'Before',
    this.afterLabel = 'After',
    this.isConfidential = false,
  });

  final String title;
  final String assetPath;
  final String expectedFilename;
  final String recommendedDimensions;
  final double aspectRatio;
  final String? subtitle;
  final String description;
  final String deviceType;
  final String orientation;
  final String wireframeKind;
  final bool isBeforeAfter;
  final String? beforeAssetPath;
  final String? afterAssetPath;
  final String beforeLabel;
  final String afterLabel;
  final bool isConfidential;
}

/// Interactive full-resolution gallery lightbox engineered to handle keyboard
/// navigation (`Escape`, `ArrowLeft`, `ArrowRight`) reliably in both standard
/// and screen-reader/semantics modes.
class ImageLightboxDialog extends StatefulWidget {
  const ImageLightboxDialog({
    super.key,
    required this.items,
    required this.initialIndex,
    required this.assets,
  });

  final List<LightboxMediaEntry> items;
  final int initialIndex;
  final AssetAvailabilityService assets;

  static Future<void> show({
    required BuildContext context,
    required List<LightboxMediaEntry> items,
    required int initialIndex,
    required AssetAvailabilityService assets,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.88),
      builder: (_) => ImageLightboxDialog(
        items: items,
        initialIndex: initialIndex.clamp(0, items.length - 1),
        assets: assets,
      ),
    );
  }

  @override
  State<ImageLightboxDialog> createState() => _ImageLightboxDialogState();
}

class _ImageLightboxDialogState extends State<ImageLightboxDialog> {
  late int _index;
  final FocusNode _focusNode = FocusNode(debugLabel: 'lightbox-root');

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _prev() {
    if (widget.items.length <= 1) return;
    setState(() {
      _index = (_index - 1 + widget.items.length) % widget.items.length;
    });
  }

  void _next() {
    if (widget.items.length <= 1) return;
    setState(() {
      _index = (_index + 1) % widget.items.length;
    });
  }

  void _close() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  bool _handleGlobalKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _close();
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _prev();
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _next();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final LightboxMediaEntry item = widget.items[_index];
    final Size screen = MediaQuery.sizeOf(context);
    final bool hasMultiple = widget.items.length > 1;

    return Actions(
      actions: <Type, Action<Intent>>{
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) {
            _close();
            return null;
          },
        ),
      },
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): _close,
          const SingleActivator(LogicalKeyboardKey.arrowLeft): _prev,
          const SingleActivator(LogicalKeyboardKey.arrowRight): _next,
        },
        child: Focus(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: (_, event) =>
              _handleGlobalKey(event) ? KeyEventResult.handled : KeyEventResult.ignored,
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: 'Image preview lightbox: ${item.title}',
            child: Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.symmetric(
                horizontal: screen.width < 600 ? 12 : 32,
                vertical: screen.width < 600 ? 16 : 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120, maxHeight: 820),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.darkBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: AppColors.darkBorder),
                  ),
                  child: Column(
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Semantics(
                                        header: true,
                                        headingLevel: 2,
                                        child: Text(
                                          item.title,
                                          style: AppTypography.cardTitle(
                                            dark: true,
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                      TagPill(
                                        label:
                                            '${item.deviceType} · ${item.orientation}'
                                                .toUpperCase(),
                                        dark: true,
                                        mono: true,
                                        compact: true,
                                      ),
                                      if (item.isConfidential)
                                        const TagPill(
                                          label: 'Confidential Preview',
                                          icon: Icons.lock_outline,
                                          dark: true,
                                          compact: true,
                                        ),
                                    ],
                                  ),
                                  if (item.subtitle != null &&
                                      item.subtitle!.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      item.subtitle!,
                                      style: AppTypography.bodySmall(dark: true),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (hasMultiple)
                              Padding(
                                padding:
                                    const EdgeInsets.only(right: AppSpacing.sm),
                                child: Text(
                                  '${_index + 1} / ${widget.items.length}',
                                  style: AppTypography.monoLabel(
                                    dark: true,
                                    color: AppColors.darkTextMuted,
                                  ),
                                ),
                              ),
                            IconButton(
                              onPressed: _close,
                              icon: const Icon(
                                Icons.close,
                                color: AppColors.darkTextPrimary,
                              ),
                              tooltip: 'Close (Esc)',
                            ),
                          ],
                        ),
                      ),
                      const Divider(color: AppColors.darkBorder, height: 1),
                      // Main canvas
                      Expanded(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal:
                                    hasMultiple && screen.width >= 640 ? 64 : 20,
                                vertical: 20,
                              ),
                              child: Center(
                                child: AnimatedSwitcher(
                                  duration: AppDurations.fast,
                                  child: KeyedSubtree(
                                    key: ValueKey<String>(
                                      '${item.assetPath}-$_index',
                                    ),
                                    child: item.isBeforeAfter
                                        ? AspectRatio(
                                            aspectRatio: item.aspectRatio,
                                            child: BeforeAfterSlider(
                                              assets: widget.assets,
                                              beforePath: item.beforeAssetPath ??
                                                  item.assetPath,
                                              afterPath: item.afterAssetPath ??
                                                  item.assetPath,
                                              beforeLabel: item.beforeLabel,
                                              afterLabel: item.afterLabel,
                                              recommendedDimensions:
                                                  item.recommendedDimensions,
                                              title: item.title,
                                            ),
                                          )
                                        : InteractiveViewer(
                                            minScale: 1.0,
                                            maxScale: 3.5,
                                            child: AspectRatio(
                                              aspectRatio: item.aspectRatio,
                                              child: PortfolioImage(
                                                assets: widget.assets,
                                                assetPath: item.assetPath,
                                                title: item.title,
                                                expectedFilename:
                                                    item.expectedFilename,
                                                recommendedDimensions:
                                                    item.recommendedDimensions,
                                                categoryLabel: item.deviceType,
                                                wireframeKind:
                                                    item.wireframeKind,
                                                aspectRatio: item.aspectRatio,
                                                fit: BoxFit.contain,
                                                dark: true,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            if (hasMultiple) ...[
                              Positioned(
                                left: 10,
                                child: _NavArrowButton(
                                  icon: Icons.chevron_left,
                                  tooltip: 'Previous (←)',
                                  onPressed: _prev,
                                ),
                              ),
                              Positioned(
                                right: 10,
                                child: _NavArrowButton(
                                  icon: Icons.chevron_right,
                                  tooltip: 'Next (→)',
                                  onPressed: _next,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Divider(color: AppColors.darkBorder, height: 1),
                      // Caption footer (no internal file paths in release builds)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm + 4,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (item.description.isNotEmpty)
                                    Text(
                                      item.description,
                                      style: AppTypography.bodySmall(dark: true)
                                          .copyWith(
                                        color: AppColors.darkTextSecondary,
                                      ),
                                    ),
                                  if (kDebugMode) ...[
                                    const SizedBox(height: 3),
                                    SelectableText(
                                      'Debug path: ${item.assetPath} · ${item.recommendedDimensions}',
                                      style: AppTypography.monoLabel(
                                        dark: true,
                                        color: AppColors.darkTextMuted,
                                        size: 10.5,
                                      ).copyWith(letterSpacing: 0.2),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _NavArrowButton extends StatelessWidget {
  const _NavArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.darkSurfaceElevated.withValues(alpha: 0.94),
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.darkBorder),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.darkTextPrimary),
        tooltip: tooltip,
      ),
    );
  }
}

/// Interactive drag- and keyboard-accessible Before & After UI comparison slider.
///
/// Places `BEFORE` cleanly top-left and `AFTER` cleanly top-right with zero
/// overlapping center captions.
class BeforeAfterSlider extends StatefulWidget {
  const BeforeAfterSlider({
    super.key,
    required this.assets,
    required this.beforePath,
    required this.afterPath,
    required this.beforeLabel,
    required this.afterLabel,
    required this.title,
    required this.recommendedDimensions,
    this.compact = false,
  });

  final AssetAvailabilityService assets;
  final String beforePath;
  final String afterPath;
  final String beforeLabel;
  final String afterLabel;
  final String title;
  final String recommendedDimensions;
  final bool compact;

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _fraction = 0.5;
  bool _focused = false;

  void _nudge(double delta) {
    setState(() {
      _fraction = (_fraction + delta).clamp(0.08, 0.92);
    });
  }

  @override
  Widget build(BuildContext context) {
    final int percent = (_fraction * 100).round();

    return Semantics(
      slider: true,
      label: '${widget.title} comparison slider',
      value: '$percent% ${widget.beforeLabel}',
      increasedValue: '${(_fraction + 0.1).clamp(0.08, 0.92) * 100 ~/ 1}%',
      decreasedValue: '${(_fraction - 0.1).clamp(0.08, 0.92) * 100 ~/ 1}%',
      onIncrease: () => _nudge(0.1),
      onDecrease: () => _nudge(-0.1),
      child: FocusableActionDetector(
        onShowFocusHighlight: (focused) => setState(() => _focused = focused),
        shortcuts: <ShortcutActivator, Intent>{
          const SingleActivator(LogicalKeyboardKey.arrowLeft):
              const _SliderAdjustIntent(-0.08),
          const SingleActivator(LogicalKeyboardKey.arrowRight):
              const _SliderAdjustIntent(0.08),
        },
        actions: <Type, Action<Intent>>{
          _SliderAdjustIntent: CallbackAction<_SliderAdjustIntent>(
            onInvoke: (intent) {
              _nudge(intent.delta);
              return null;
            },
          ),
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double splitX = width * _fraction;

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (details) {
                if (width <= 0) return;
                setState(() {
                  _fraction = (details.localPosition.dx / width).clamp(0.08, 0.92);
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd + 2),
                  border: Border.all(
                    color:
                        _focused ? AppColors.focusRingLight : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // After layer (full right background, no colliding title overlay)
                      PortfolioImage(
                        assets: widget.assets,
                        assetPath: widget.afterPath,
                        title: '',
                        expectedFilename: widget.afterPath.split('/').last,
                        recommendedDimensions: widget.recommendedDimensions,
                        wireframeKind: 'store_grid',
                        accentColor: AppColors.electricBlue,
                        compact: widget.compact,
                      ),
                      // Before layer clipped to left side
                      ClipRect(
                        clipper: _LeftClipper(splitX),
                        child: PortfolioImage(
                          assets: widget.assets,
                          assetPath: widget.beforePath,
                          title: '',
                          expectedFilename: widget.beforePath.split('/').last,
                          recommendedDimensions: widget.recommendedDimensions,
                          wireframeKind: 'table_wide',
                          accentColor: AppColors.darkTextMuted,
                          dark: true,
                          compact: widget.compact,
                        ),
                      ),
                      // Distinct non-overlapping corner pills
                      Positioned(
                        top: widget.compact ? 8 : 12,
                        left: widget.compact ? 8 : 12,
                        child: _CornerBadge(
                          label: widget.beforeLabel.toUpperCase(),
                          dark: true,
                        ),
                      ),
                      Positioned(
                        top: widget.compact ? 8 : 12,
                        right: widget.compact ? 8 : 12,
                        child: _CornerBadge(
                          label: widget.afterLabel.toUpperCase(),
                          dark: false,
                        ),
                      ),
                      // Subtle divider + tactile drag handle
                      Positioned(
                        left: splitX - 1,
                        top: 0,
                        bottom: 0,
                        child: Container(width: 2, color: Colors.white),
                      ),
                      Positioned(
                        left: splitX - 18,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.lightBorderStrong,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.compare_arrows_rounded,
                              size: 18,
                              color: AppColors.darkBg,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SliderAdjustIntent extends Intent {
  const _SliderAdjustIntent(this.delta);
  final double delta;
}

class _CornerBadge extends StatelessWidget {
  const _CornerBadge({required this.label, required this.dark});

  final String label;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: dark
            ? AppColors.darkBg.withValues(alpha: 0.92)
            : Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(
          color: dark ? AppColors.darkBorder : AppColors.lightBorderStrong,
        ),
      ),
      child: Text(
        label,
        style: AppTypography.monoLabel(
          dark: dark,
          color: dark ? AppColors.darkTextPrimary : AppColors.electricBlueStrong,
          size: 9.5,
        ),
      ),
    );
  }
}

class _LeftClipper extends CustomClipper<Rect> {
  _LeftClipper(this.width);
  final double width;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, width, size.height);

  @override
  bool shouldReclip(covariant _LeftClipper oldClipper) =>
      oldClipper.width != width;
}
