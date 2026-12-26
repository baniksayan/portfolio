import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/section_ids.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/repositories/portfolio_repository.dart';
import '../../../shared/widgets/app_footer.dart';
import '../../../shared/widgets/resume_action_helper.dart';
import '../../about/views/about_section.dart';
import '../../certifications/views/certifications_section.dart';
import '../../contact/views/contact_section.dart';
import '../../experience/views/experience_section.dart';
import '../../github/views/github_section.dart';
import '../../projects/views/projects_section.dart';
import '../../skills/views/skills_section.dart';
import '../../ui_showcase/views/ui_showcase_section.dart';
import '../controllers/portfolio_controller.dart';
import '../widgets/hero_section.dart';
import '../widgets/portfolio_nav_bar.dart';

/// Main scrollable portfolio page orchestrating navigation, scroll-spy,
/// reading progress, and all portfolio sections.
class PortfolioHomePage extends StatefulWidget {
  const PortfolioHomePage({
    super.key,
    required this.controller,
    required this.bundle,
    required this.onOpenProject,
    this.initialSection,
  });

  final PortfolioController controller;
  final PortfolioBundle bundle;
  final ValueChanged<String> onOpenProject;
  final PortfolioSectionId? initialSection;

  @override
  State<PortfolioHomePage> createState() => _PortfolioHomePageState();
}

class _PortfolioHomePageState extends State<PortfolioHomePage> {
  final ScrollController _scrollController = ScrollController();
  final Map<PortfolioSectionId, GlobalKey> _sectionKeys =
      <PortfolioSectionId, GlobalKey>{
    for (final PortfolioSectionId id in PortfolioSectionId.values)
      id: GlobalKey(debugLabel: 'section-${id.slug}'),
  };

  PortfolioSectionId _activeSection = PortfolioSectionId.home;
  double _scrollProgress = 0;
  bool _overDarkHero = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (widget.initialSection != null &&
        widget.initialSection != PortfolioSectionId.home) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToSection(widget.initialSection!);
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final ScrollPosition pos = _scrollController.position;
    final double progress = pos.maxScrollExtent <= 0
        ? 0
        : (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);

    // Determine whether nav bar still floats above the dark hero.
    bool overHero = true;
    final BuildContext? aboutCtx =
        _sectionKeys[PortfolioSectionId.about]?.currentContext;
    if (aboutCtx != null) {
      final RenderBox? box = aboutCtx.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final double aboutTop = box.localToGlobal(Offset.zero).dy;
        overHero = aboutTop > AppSpacing.navBarHeight + 8;
      }
    }

    // Active section scroll-spy
    PortfolioSectionId current = PortfolioSectionId.home;
    for (final PortfolioSectionId id in PortfolioSectionId.values) {
      final BuildContext? ctx = _sectionKeys[id]?.currentContext;
      if (ctx == null) continue;
      final RenderBox? box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final double top = box.localToGlobal(Offset.zero).dy;
      if (top <= AppSpacing.navBarHeight + 160) {
        current = id;
      }
    }

    if ((progress - _scrollProgress).abs() > 0.002 ||
        overHero != _overDarkHero ||
        current != _activeSection) {
      setState(() {
        _scrollProgress = progress;
        _overDarkHero = overHero;
        _activeSection = current;
      });
    }
  }

  void _scrollToSection(PortfolioSectionId id) {
    final bool disableMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (id == PortfolioSectionId.home) {
      if (_scrollController.hasClients) {
        if (disableMotion) {
          _scrollController.jumpTo(0);
        } else {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
          );
        }
      }
      return;
    }

    final BuildContext? ctx = _sectionKeys[id]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: disableMotion ? Duration.zero : const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      alignment: 0,
    );
  }

  void _downloadResume() {
    handleResumeDownload(
      context: context,
      profile: widget.bundle.profile,
      assets: widget.bundle.assets,
    );
  }

  @override
  Widget build(BuildContext context) {
    final PortfolioBundle bundle = widget.bundle;

    return Title(
      title: '${bundle.profile.fullName} | ${bundle.profile.title}',
      color: AppColors.darkBg,
      child: Scaffold(
        backgroundColor: AppColors.darkBg,
        body: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  KeyedSubtree(
                    key: _sectionKeys[PortfolioSectionId.home],
                    child: HeroSection(
                      profile: bundle.profile,
                      assets: bundle.assets,
                      onExploreWork: () =>
                          _scrollToSection(PortfolioSectionId.projects),
                      onDownloadResume: _downloadResume,
                      onGetInTouch: () =>
                          _scrollToSection(PortfolioSectionId.contact),
                    ),
                  ),
                  KeyedSubtree(
                    key: _sectionKeys[PortfolioSectionId.about],
                    child: AboutSection(
                      profile: bundle.profile,
                      assets: bundle.assets,
                    ),
                  ),
                  KeyedSubtree(
                    key: _sectionKeys[PortfolioSectionId.experience],
                    child: ExperienceSection(
                      items: bundle.experience,
                      projects: bundle.projects,
                      experienceStartDate: bundle.profile.experienceStartDate,
                      onOpenProject: widget.onOpenProject,
                    ),
                  ),
                  KeyedSubtree(
                    key: _sectionKeys[PortfolioSectionId.projects],
                    child: ListenableBuilder(
                      listenable: widget.controller,
                      builder: (context, _) {
                        return ProjectsSection(
                          projects: bundle.projects,
                          assets: bundle.assets,
                          selectedCategory:
                              widget.controller.selectedProjectCategory,
                          onSelectCategory:
                              widget.controller.setProjectCategory,
                          onOpenProject: widget.onOpenProject,
                        );
                      },
                    ),
                  ),
                  KeyedSubtree(
                    key: _sectionKeys[PortfolioSectionId.uiShowcase],
                    child: ListenableBuilder(
                      listenable: widget.controller,
                      builder: (context, _) {
                        return UiShowcaseSection(
                          categories: bundle.uiShowcaseCategories,
                          items: bundle.uiShowcaseItems,
                          assets: bundle.assets,
                          selectedCategory:
                              widget.controller.selectedShowcaseCategory,
                          onSelectCategory:
                              widget.controller.setShowcaseCategory,
                          onOpenProject: widget.onOpenProject,
                        );
                      },
                    ),
                  ),
                  KeyedSubtree(
                    key: _sectionKeys[PortfolioSectionId.skills],
                    child: ListenableBuilder(
                      listenable: widget.controller,
                      builder: (context, _) {
                        return SkillsSection(
                          categories: bundle.skills,
                          highlightedSkill:
                              widget.controller.selectedSkillHighlight,
                          onToggleSkill:
                              widget.controller.toggleSkillHighlight,
                        );
                      },
                    ),
                  ),
                  KeyedSubtree(
                    key: _sectionKeys[PortfolioSectionId.certifications],
                    child: CertificationsSection(
                      certifications: bundle.certifications,
                      assets: bundle.assets,
                    ),
                  ),
                  GithubSection(
                    profileUrl: bundle.profile.githubUrl,
                    handle: bundle.profile.githubHandle,
                    repositories: bundle.githubRepos,
                  ),
                  KeyedSubtree(
                    key: _sectionKeys[PortfolioSectionId.contact],
                    child: ContactSection(
                      profile: bundle.profile,
                      onDownloadResume: _downloadResume,
                    ),
                  ),
                  AppFooter(
                    profile: bundle.profile,
                    onNavigateTop: () =>
                        _scrollToSection(PortfolioSectionId.home),
                  ),
                ],
              ),
            ),
            // Persistent theme-aware sticky top bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: PortfolioNavBar(
                profile: bundle.profile,
                activeSection: _activeSection,
                overDarkHero: _overDarkHero,
                scrollProgress: _scrollProgress,
                onSelectSection: _scrollToSection,
                onDownloadResume: _downloadResume,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
