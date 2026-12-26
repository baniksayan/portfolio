import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/equal_height_grid.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/project.dart';
import '../../../data/sources/asset_availability_service.dart';
import '../widgets/project_card.dart';

/// Dynamic project showcase section powered entirely by `assets/data/projects.json`.
///
/// Uses balanced equal-height rows and keyboard-accessible filter controls.
class ProjectsSection extends StatelessWidget {
  const ProjectsSection({
    super.key,
    required this.projects,
    required this.assets,
    required this.selectedCategory,
    required this.onSelectCategory,
    required this.onOpenProject,
  });

  final List<Project> projects;
  final AssetAvailabilityService assets;
  final String selectedCategory;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<String> onOpenProject;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;

    final Set<String> categoriesSet = <String>{'All', 'Featured'};
    for (final Project p in projects) {
      if (p.category.trim().isNotEmpty) categoriesSet.add(p.category.trim());
    }
    final List<String> filters = categoriesSet.toList(growable: false);

    final List<Project> filtered = switch (selectedCategory) {
      'All' => projects,
      'Featured' => projects.where((p) => p.featured).toList(growable: false),
      _ => projects
          .where((p) => p.category == selectedCategory)
          .toList(growable: false),
    };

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
              SectionHeader(
                eyebrow: 'Featured Projects',
                title:
                    'Applications built across enterprise, business, and personal work.',
                subtitle:
                    'Select any project to inspect its architecture, features, and dedicated mobile, tablet, web, or KDS galleries.',
                trailing: Text(
                  '${filtered.length} ${filtered.length == 1 ? "project" : "projects"} shown',
                  style: AppTypography.monoLabel(
                    color: AppColors.lightTextMuted,
                    size: 11.5,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final String category in filters)
                    _FilterPill(
                      label: category,
                      selected: selectedCategory == category,
                      onTap: () => onSelectCategory(category),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              AnimatedSwitcher(
                duration: AppDurations.normal,
                switchInCurve: Curves.easeOutCubic,
                child: filtered.isEmpty
                    ? Container(
                        key: const ValueKey<String>('empty-projects'),
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.xxl),
                        decoration: BoxDecoration(
                          color: AppColors.lightBgAlt,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusLg),
                          border: Border.all(color: AppColors.lightBorder),
                        ),
                        child: Text(
                          'No projects match "$selectedCategory" yet.',
                          textAlign: TextAlign.center,
                          style: AppTypography.body(),
                        ),
                      )
                    : LayoutBuilder(
                        key: ValueKey<String>(selectedCategory),
                        builder: (context, constraints) {
                          final int cols = constraints.maxWidth >= 1040
                              ? 3
                              : constraints.maxWidth >= 660
                                  ? 2
                                  : 1;
                          return EqualHeightGrid(
                            maxColumns: cols,
                            spacing: 24,
                            runSpacing: 24,
                            children: [
                              for (final Project project in filtered)
                                ProjectCard(
                                  project: project,
                                  assets: assets,
                                  onTap: () => onOpenProject(project.id),
                                ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatefulWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_FilterPill> createState() => _FilterPillState();
}

class _FilterPillState extends State<_FilterPill> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: widget.selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onFocusChange: (f) => setState(() => _focused = f),
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: AnimatedContainer(
            duration: AppDurations.fast,
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
            decoration: BoxDecoration(
              color: widget.selected ? AppColors.darkBg : AppColors.lightBgAlt,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              border: Border.all(
                color: _focused
                    ? AppColors.focusRingLight
                    : widget.selected
                        ? AppColors.darkBg
                        : AppColors.lightBorder,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Text(
              widget.label,
              style: AppTypography.bodySmall().copyWith(
                fontSize: 13.5,
                fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w500,
                color:
                    widget.selected ? Colors.white : AppColors.lightTextSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
