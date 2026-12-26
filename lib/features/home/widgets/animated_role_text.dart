import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Cycles through role labels with a calm cross-fade and subtle lift.
/// Automatically stays static when reduced-motion accessibility is enabled.
class AnimatedRoleText extends StatefulWidget {
  const AnimatedRoleText({
    super.key,
    required this.roles,
    this.fontSize = 18,
  });

  final List<String> roles;
  final double fontSize;

  @override
  State<AnimatedRoleText> createState() => _AnimatedRoleTextState();
}

class _AnimatedRoleTextState extends State<AnimatedRoleText> {
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startTimer());
  }

  void _startTimer() {
    if (!mounted || widget.roles.length <= 1) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;

    _timer?.cancel();
    _timer = Timer.periodic(AppDurations.roleCycle, (_) {
      if (!mounted) return;
      setState(() {
        _index = (_index + 1) % widget.roles.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> safeRoles =
        widget.roles.isEmpty ? const <String>['Flutter Developer'] : widget.roles;
    final String current = safeRoles[_index % safeRoles.length];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.accentGradient,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: AnimatedSwitcher(
            duration: AppDurations.normal,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.25),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Text(
              current,
              key: ValueKey<String>(current),
              style: AppTypography.monoLabel(
                dark: true,
                color: AppColors.electricBlueLight,
                size: widget.fontSize,
              ).copyWith(
                fontWeight: FontWeight.w500,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
