import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/external_link_helper.dart';
import '../../../data/models/project.dart';
import '../../../data/repositories/portfolio_repository.dart';
import '../../../shared/widgets/app_footer.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/tag_pill.dart';
import '../widgets/gallery_device_selector.dart';
import '../widgets/project_gallery_view.dart';

/// Deep-linkable reusable case-study page supporting dynamic device galleries,
/// companion repositories, confidentiality labels, and edge-to-edge alignment.
class ProjectDetailPage extends StatefulWidget {
  const ProjectDetailPage({
    super.key,
    required this.bundle,
    required this.projectId,
    required this.onBackHome,
    required this.onOpenProject,
  });

  final PortfolioBundle bundle;
  final String projectId;
  final VoidCallback onBackHome;
  final ValueChanged<String> onOpenProject;

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  final ScrollController _scrollController = ScrollController();
  int _selectedGroupIndex = 0;
  bool _showDeviceFrames = true;

  @override
  void didUpdateWidget(covariant ProjectDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.projectId != widget.projectId) {
      _selectedGroupIndex = 0;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Project? project = widget.bundle.findProjectById(widget.projectId);
    final double width = MediaQuery.sizeOf(context).width;

    if (project == null) {
      return Scaffold(
        backgroundColor: AppColors.lightBg,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  headingLevel: 1,
                  child: Text(
                    'Project not found',
                    style: AppTypography.sectionTitle(width),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'The requested project could not be found. It may have been moved or renamed.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body(),
                ),
                const SizedBox(height: AppSpacing.lg),
                PortfolioButton(
                  label: 'Back to Portfolio',
                  icon: Icons.arrow_back_rounded,
                  onPressed: widget.onBackHome,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final List<Project> allProjects = widget.bundle.projects;
    final int currentIndex = allProjects.indexWhere((p) => p.id == project.id);
    final Project? prevProject =
        currentIndex > 0 ? allProjects[currentIndex - 1] : null;
    final Project? nextProject =
        currentIndex >= 0 && currentIndex < allProjects.length - 1
            ? allProjects[currentIndex + 1]
            : null;

    final List<ProjectGalleryGroup> groups = project.galleryGroups;
    final int safeIndex =
        groups.isEmpty ? 0 : _selectedGroupIndex.clamp(0, groups.length - 1);

    final String? repoUrl = project.publicRepositoryUrl;
    final List<ProjectRepoLink> companionRepos =
        project.publicCompanionRepositories;
    final String? liveUrl = project.validLiveUrl;

    return Title(
      title: '${project.title} | ${widget.bundle.profile.fullName}',
      color: AppColors.darkBg,
      child: Scaffold(
        backgroundColor: AppColors.lightBg,
        body: SingleChildScrollView(
          controller: _scrollController,
          physics: const ClampingScrollPhysics(),
          child: Column(
            children: [
              // Dark case-study header band
              Container(
                width: double.infinity,
                decoration:
                    const BoxDecoration(gradient: AppColors.darkHeroGradient),
                padding: EdgeInsets.fromLTRB(
                  AppBreakpoints.horizontalPadding(width),
                  28,
                  AppBreakpoints.horizontalPadding(width),
                  64,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppBreakpoints.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top bar spread edge-to-edge
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              InkWell(
                                onTap: widget.onBackHome,
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.arrow_back_rounded,
                                        size: 18,
                                        color: AppColors.darkTextPrimary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Back to Portfolio',
                                        style: AppTypography.label(dark: true),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Text(
                                widget.bundle.profile.fullName,
                                style: AppTypography.monoLabel(
                                  dark: true,
                                  color: AppColors.darkTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            TagPill(
                              label: project.isConfidential
                                  ? 'Professional Experience / Confidential Product'
                                  : project.category,
                              icon: project.isConfidential
                                  ? Icons.lock_outline_rounded
                                  : null,
                              dark: true,
                              backgroundColor: AppColors.electricBlue
                                  .withValues(alpha: 0.16),
                              borderColor: AppColors.electricBlueLight
                                  .withValues(alpha: 0.35),
                              textColor: AppColors.electricBlueLight,
                            ),
                            TagPill.status(project.status, dark: true),
                            if (project.company != null &&
                                project.company!.isNotEmpty)
                              TagPill(
                                label: project.company!,
                                icon: Icons.business_outlined,
                                dark: true,
                              ),
                            if (project.dateRangeLabel.isNotEmpty)
                              TagPill(
                                label: project.dateRangeLabel,
                                mono: true,
                                dark: true,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Semantics(
                          header: true,
                          headingLevel: 1,
                          child: Text(
                            project.title,
                            style: AppTypography.pageTitle(width, dark: true),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 740),
                          child: Text(
                            project.subtitle,
                            style: AppTypography.bodyLarge(dark: true).copyWith(
                              fontSize: 18,
                              color: AppColors.darkTextSecondary,
                            ),
                          ),
                        ),
                        if (repoUrl != null ||
                            liveUrl != null ||
                            companionRepos.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.lg),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              if (liveUrl != null)
                                Semantics(
                                  link: true,
                                  child: PortfolioButton(
                                    label: 'Visit Live Website',
                                    icon: Icons.open_in_new_rounded,
                                    onPressed: () =>
                                        ExternalLinkHelper.openUrl(liveUrl),
                                  ),
                                ),
                              if (repoUrl != null)
                                Semantics(
                                  link: true,
                                  child: PortfolioButton(
                                    label: 'View Source on GitHub',
                                    icon: Icons.code_rounded,
                                    variant: liveUrl != null
                                        ? PortfolioButtonVariant.darkOutline
                                        : PortfolioButtonVariant.primary,
                                    onPressed: () =>
                                        ExternalLinkHelper.openUrl(repoUrl),
                                  ),
                                ),
                              for (final ProjectRepoLink comp in companionRepos)
                                Semantics(
                                  link: true,
                                  child: PortfolioButton(
                                    label: comp.label,
                                    icon: Icons.code_rounded,
                                    variant: PortfolioButtonVariant.darkOutline,
                                    onPressed: () =>
                                        ExternalLinkHelper.openUrl(comp.url),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              // Main light case-study content
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppBreakpoints.horizontalPadding(width),
                  vertical: AppSpacing.xxl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppBreakpoints.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (project.isConfidential &&
                            project.confidentialityNotice != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.md + 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                              border:
                                  Border.all(color: const Color(0xFFFDE68A)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.shield_outlined,
                                  size: 20,
                                  color: Color(0xFF92400E),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Confidentiality Notice',
                                        style: AppTypography.label(
                                          color: const Color(0xFF92400E),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        project.confidentialityNotice!,
                                        style:
                                            AppTypography.bodySmall().copyWith(
                                          color: const Color(0xFF78350F),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                        // Overview + Metadata sidebar
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final bool wide = constraints.maxWidth >= 900;
                            final Widget overview = Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'OVERVIEW',
                                  style: AppTypography.monoLabel(),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                for (final String para
                                    in project.description.split('\n\n')) ...[
                                  Text(
                                    para,
                                    style: AppTypography.bodyLarge().copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                ],
                                if (project.roleSummary != null &&
                                    project.roleSummary!.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    'ROLE & CONTRIBUTION',
                                    style: AppTypography.monoLabel(
                                      color: AppColors.lightTextMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    project.roleSummary!,
                                    style: AppTypography.body(),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                ],
                                if (project.highlights.isNotEmpty) ...[
                                  Text(
                                    'KEY HIGHLIGHTS',
                                    style: AppTypography.monoLabel(
                                      color: AppColors.lightTextMuted,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  for (final String h in project.highlights)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Padding(
                                            padding: EdgeInsets.only(top: 4),
                                            child: Icon(
                                              Icons
                                                  .check_circle_outline_rounded,
                                              size: 16,
                                              color: AppColors.electricBlue,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              h,
                                              style:
                                                  AppTypography.body(size: 14.5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ],
                            );

                            final Widget sidebar = Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: AppColors.lightBgAlt,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusLg),
                                border:
                                    Border.all(color: AppColors.lightBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _MetaRow(
                                    label: 'Project Type',
                                    value: project.projectType,
                                  ),
                                  if (project.architecture != null &&
                                      project.architecture!.isNotEmpty)
                                    _MetaRow(
                                      label: 'Architecture',
                                      value: project.architecture!,
                                    ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    'PLATFORMS',
                                    style: AppTypography.monoLabel(
                                      color: AppColors.lightTextMuted,
                                      size: 10.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      for (final String pl in project.platforms)
                                        TagPill(label: pl, compact: true),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    'TECHNOLOGIES',
                                    style: AppTypography.monoLabel(
                                      color: AppColors.lightTextMuted,
                                      size: 10.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      for (final String t
                                          in project.technologies)
                                        TagPill(
                                          label: t,
                                          compact: true,
                                          backgroundColor: Colors.white,
                                        ),
                                    ],
                                  ),
                                  if (project.features.isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      'FEATURES COVERED',
                                      style: AppTypography.monoLabel(
                                        color: AppColors.lightTextMuted,
                                        size: 10.5,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        for (final String f in project.features)
                                          TagPill(
                                            label: f,
                                            compact: true,
                                            backgroundColor: Colors.white,
                                          ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            );

                            if (wide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 7, child: overview),
                                  const SizedBox(width: AppSpacing.xxl),
                                  Expanded(flex: 4, child: sidebar),
                                ],
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                overview,
                                const SizedBox(height: AppSpacing.xl),
                                sidebar,
                              ],
                            );
                          },
                        ),
                        // Galleries
                        if (groups.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxxl),
                          const Divider(color: AppColors.lightBorder, height: 1),
                          const SizedBox(height: AppSpacing.xxl),
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 16,
                              runSpacing: 14,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SCREENSHOT GALLERIES',
                                      style: AppTypography.monoLabel(),
                                    ),
                                    const SizedBox(height: 6),
                                    Semantics(
                                      header: true,
                                      headingLevel: 2,
                                      child: Text(
                                        groups.length > 1
                                            ? 'Separate platform showcases'
                                            : groups.first.label,
                                        style: AppTypography.sectionTitle(width)
                                            .copyWith(
                                          fontSize: width >= 600 ? 28 : 24,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Device frames',
                                      style: AppTypography.bodySmall(),
                                    ),
                                    const SizedBox(width: 6),
                                    Switch.adaptive(
                                      value: _showDeviceFrames,
                                      onChanged: (value) => setState(
                                        () => _showDeviceFrames = value,
                                      ),
                                      activeThumbColor: AppColors.electricBlue,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (groups.length > 1) ...[
                            const SizedBox(height: AppSpacing.lg),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: GalleryDeviceSelector(
                                groups: groups,
                                selectedIndex: safeIndex,
                                onSelected: (index) => setState(
                                  () => _selectedGroupIndex = index,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          AnimatedSwitcher(
                            duration: AppDurations.normal,
                            child: KeyedSubtree(
                              key: ValueKey<String>(
                                '${project.id}-${groups[safeIndex].id}',
                              ),
                              child: ProjectGalleryView(
                                project: project,
                                group: groups[safeIndex],
                                assets: widget.bundle.assets,
                                showDeviceFrames: _showDeviceFrames,
                              ),
                            ),
                          ),
                        ],
                        // Prev / Next navigation spread cleanly edge-to-edge
                        const SizedBox(height: AppSpacing.xxxl),
                        const Divider(color: AppColors.lightBorder, height: 1),
                        const SizedBox(height: AppSpacing.xl),
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            runSpacing: 12,
                            spacing: 12,
                            children: [
                              if (prevProject != null)
                                PortfolioButton(
                                  label: '← ${prevProject.title}',
                                  variant: PortfolioButtonVariant.lightOutline,
                                  onPressed: () =>
                                      widget.onOpenProject(prevProject.id),
                                )
                              else
                                const SizedBox.shrink(),
                              if (nextProject != null)
                                PortfolioButton(
                                  label: '${nextProject.title} →',
                                  variant: PortfolioButtonVariant.darkSolid,
                                  onPressed: () =>
                                      widget.onOpenProject(nextProject.id),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AppFooter(
                profile: widget.bundle.profile,
                onNavigateTop: () {
                  if (_scrollController.hasClients) {
                    _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTypography.monoLabel(
              color: AppColors.lightTextMuted,
              size: 10.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTypography.label().copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
