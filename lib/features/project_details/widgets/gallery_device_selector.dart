import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/project.dart';

/// Keyboard-accessible segmented selector keeping platform galleries strictly
/// distinct (e.g. `[Mobile]` vs `[Tablet]` for ServiceWorks, `[POS Tablet]` vs `[KDS]`).
class GalleryDeviceSelector extends StatelessWidget {
  const GalleryDeviceSelector({
    super.key,
    required this.groups,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<ProjectGalleryGroup> groups;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.lightBgMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd + 2),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (int i = 0; i < groups.length; i++)
            _DeviceTab(
              group: groups[i],
              selected: i == selectedIndex,
              onTap: () => onSelected(i),
            ),
        ],
      ),
    );
  }
}

class _DeviceTab extends StatefulWidget {
  const _DeviceTab({
    required this.group,
    required this.selected,
    required this.onTap,
  });

  final ProjectGalleryGroup group;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_DeviceTab> createState() => _DeviceTabState();
}

class _DeviceTabState extends State<_DeviceTab> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final IconData icon = switch (widget.group.deviceType) {
      'tablet' => Icons.tablet_mac_rounded,
      'kds' => Icons.monitor_rounded,
      'web' => Icons.language_rounded,
      'desktop' => Icons.desktop_windows_rounded,
      _ => Icons.smartphone_rounded,
    };

    return Semantics(
      button: true,
      selected: widget.selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onFocusChange: (f) => setState(() => _focused = f),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm + 2),
          child: AnimatedContainer(
            duration: AppDurations.fast,
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 42),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: widget.selected ? AppColors.darkBg : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm + 2),
              border: Border.all(
                color: _focused ? AppColors.focusRingLight : Colors.transparent,
                width: 2,
              ),
              boxShadow: widget.selected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: widget.selected
                      ? Colors.white
                      : AppColors.lightTextSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.group.label,
                  style: AppTypography.label(
                    color: widget.selected
                        ? Colors.white
                        : AppColors.lightTextPrimary,
                  ).copyWith(fontSize: 13.5),
                ),
                const SizedBox(width: 7),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: widget.selected
                        ? Colors.white.withValues(alpha: 0.16)
                        : AppColors.lightBorder.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    '${widget.group.items.length}',
                    style: AppTypography.monoLabel(
                      dark: widget.selected,
                      color: widget.selected
                          ? Colors.white
                          : AppColors.lightTextSecondary,
                      size: 10.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
