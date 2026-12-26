import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/project.dart';
import '../../../data/sources/asset_availability_service.dart';
import '../widgets/project_card.dart';

/// Dynamic project showcase section powered entirely by `assets/data/projects.json`.
///
/// Supports any number of projects and categories without modifying UI code.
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

    // Build filter pills dynamically from loaded project categories.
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
                title: 'Applications built across enterprise, business, and personal work.',
                subtitle:
                    'Select any project to inspect its architecture, features, and dedicated mobile, tablet, web, or KDS screenshot galleries.',
                trailing: Text(
                  '${filtered.length} ${filtered.length == 1 ? "project" : "projects"} shown',
                  style: AppTypography.monoLabel(
                    color: AppColors.lightTextMuted,
                    size: 11.5,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              // Animated filter pills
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
                          const double gap = 24;
                          final double cardWidth =
                              (constraints.maxWidth - gap * (cols - 1)) / cols;
                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              for (final Project project in filtered)
                                SizedBox(
                                  width: cardWidth,
                                  child: ProjectCard(
                                    project: project,
                                    assets: assets,
                                    onTap: () => onOpenProject(project.id),
                                  ),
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.darkBg : AppColors.lightBgAlt,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(
              color: selected ? AppColors.darkBg : AppColors.lightBorder,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.bodySmall().copyWith(
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? Colors.white : AppColors.lightTextSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
