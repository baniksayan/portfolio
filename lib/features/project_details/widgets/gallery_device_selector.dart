import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/project.dart';

/// Segmented selector keeping platform galleries strictly distinct (for example
/// `[Mobile]` vs `[Tablet]` for ServiceWorks, or `[POS Tablet]` vs `[KDS]`).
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

class _DeviceTab extends StatelessWidget {
  const _DeviceTab({
    required this.group,
    required this.selected,
    required this.onTap,
  });

  final ProjectGalleryGroup group;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final IconData icon = switch (group.deviceType) {
      'tablet' => Icons.tablet_mac_rounded,
      'kds' => Icons.monitor_rounded,
      'web' => Icons.language_rounded,
      'desktop' => Icons.desktop_windows_rounded,
      _ => Icons.smartphone_rounded,
    };

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.darkBg : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm + 2),
            boxShadow: selected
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
                color: selected ? Colors.white : AppColors.lightTextSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                group.label,
                style: AppTypography.label(
                  color: selected ? Colors.white : AppColors.lightTextPrimary,
                ).copyWith(fontSize: 13.5),
              ),
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.16)
                      : AppColors.lightBorder.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  '${group.items.length}',
                  style: AppTypography.monoLabel(
                    dark: selected,
                    color: selected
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
    );
  }
}
