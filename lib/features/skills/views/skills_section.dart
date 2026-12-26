import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/equal_height_grid.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/skill_category.dart';

/// Categorized technical skills grid using balanced equal-height rows
/// (`3 + 3 + 2 + 2` for 10 categories) and keyboard-accessible interactive chips.
class SkillsSection extends StatelessWidget {
  const SkillsSection({
    super.key,
    required this.categories,
    required this.highlightedSkill,
    required this.onToggleSkill,
  });

  final List<SkillCategory> categories;
  final String? highlightedSkill;
  final ValueChanged<String> onToggleSkill;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;

    return Container(
      width: double.infinity,
      color: AppColors.lightBg,
      padding: EdgeInsets.symmetric(
        horizontal: AppBreakpoints.horizontalPadding(width),
        vertical: AppSpacing.sectionVertical(width),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                eyebrow: 'Technical Skills',
                title: 'Capabilities organized by engineering discipline.',
                subtitle:
                    'Tools, frameworks, architectures, and workflows used across real-world mobile, tablet, web, and desktop projects. No arbitrary percentage bars.',
              ),
              const SizedBox(height: AppSpacing.xxl),
              LayoutBuilder(
                builder: (context, constraints) {
                  final int cols = constraints.maxWidth >= 1060
                      ? 3
                      : constraints.maxWidth >= 640
                          ? 2
                          : 1;
                  return EqualHeightGrid(
                    maxColumns: cols,
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      for (final SkillCategory category in categories)
                        _SkillCategoryCard(
                          category: category,
                          highlightedSkill: highlightedSkill,
                          onToggleSkill: onToggleSkill,
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillCategoryCard extends StatelessWidget {
  const _SkillCategoryCard({
    required this.category,
    required this.highlightedSkill,
    required this.onToggleSkill,
  });

  final SkillCategory category;
  final String? highlightedSkill;
  final ValueChanged<String> onToggleSkill;

  IconData _resolveIcon(String key) {
    return switch (key) {
      'terminal' => Icons.terminal_rounded,
      'layers' => Icons.layers_outlined,
      'account_tree' => Icons.account_tree_outlined,
      'sync_alt' => Icons.sync_alt_rounded,
      'storage' => Icons.storage_rounded,
      'cloud' => Icons.cloud_outlined,
      'design_services' => Icons.design_services_outlined,
      'build' => Icons.build_outlined,
      'devices' => Icons.devices_rounded,
      'verified' => Icons.verified_outlined,
      _ => Icons.code_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.lightBgAlt,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.electricBlue.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.electricBlue.withValues(alpha: 0.18),
                  ),
                ),
                child: Icon(
                  _resolveIcon(category.iconKey),
                  size: 19,
                  color: AppColors.electricBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category.title,
                  style: AppTypography.cardTitle(size: 17),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            category.description,
            style: AppTypography.bodySmall(),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final String skill in category.skills)
                _InteractiveSkillChip(
                  label: skill,
                  highlighted: highlightedSkill == skill,
                  onTap: () => onToggleSkill(skill),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InteractiveSkillChip extends StatefulWidget {
  const _InteractiveSkillChip({
    required this.label,
    required this.highlighted,
    required this.onTap,
  });

  final String label;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  State<_InteractiveSkillChip> createState() => _InteractiveSkillChipState();
}

class _InteractiveSkillChipState extends State<_InteractiveSkillChip> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool active = widget.highlighted;
    return Semantics(
      button: true,
      selected: active,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            onFocusChange: (f) => setState(() => _focused = f),
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: AnimatedContainer(
              duration: AppDurations.fast,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: active
                    ? AppColors.electricBlue
                    : _hovered
                        ? AppColors.electricBlue.withValues(alpha: 0.08)
                        : Colors.white,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(
                  color: _focused
                      ? AppColors.focusRingLight
                      : active
                          ? AppColors.electricBlue
                          : _hovered
                              ? AppColors.electricBlue.withValues(alpha: 0.4)
                              : AppColors.lightBorder,
                  width: _focused ? 2 : 1,
                ),
              ),
              child: Text(
                widget.label,
                style: AppTypography.bodySmall().copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: active ? Colors.white : AppColors.lightTextPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
