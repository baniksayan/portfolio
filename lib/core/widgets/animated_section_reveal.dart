import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// Smoothly reveals its child with a subtle fade and vertical lift once it enters
/// the viewport or mounts. Automatically skips motion when reduced motion is enabled.
class AnimatedSectionReveal extends StatefulWidget {
  const AnimatedSectionReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 18,
    this.visibleImmediately = false,
  });

  final Widget child;
  final Duration delay;
  final double offsetY;
  final bool visibleImmediately;

  @override
  State<AnimatedSectionReveal> createState() => _AnimatedSectionRevealState();
}

class _AnimatedSectionRevealState extends State<AnimatedSectionReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  bool _triggered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.reveal,
      value: widget.visibleImmediately ? 1 : 0,
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.85, curve: Curves.easeOutCubic),
    );
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    if (!widget.visibleImmediately) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _trigger());
    }
  }

  void _trigger() {
    if (_triggered || !mounted) return;
    _triggered = true;
    final bool disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _controller.value = 1;
      return;
    }
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _slide.value,
            child: child,
          ),
        );
      },
    );
  }
}
