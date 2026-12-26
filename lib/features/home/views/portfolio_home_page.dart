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

/// Main scrollable portfolio page engineered for silky-smooth 60/120fps scrolling.
///
/// Key optimizations:
/// - Zero `setState()` calls inside scroll listeners (drives navbar & progress bar
///   exclusively via targeted `ValueNotifier`s).
/// - Throttled scroll-spy offset checks (`>= 20 px` delta).
/// - Every section isolated in its own `RepaintBoundary` so CanvasKit caches
///   rasterized GPU layers and only translates them during scroll.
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

  final ValueNotifier<PortfolioSectionId> _activeSection =
      ValueNotifier<PortfolioSectionId>(PortfolioSectionId.home);
  final ValueNotifier<double> _scrollProgress = ValueNotifier<double>(0);
  final ValueNotifier<bool> _overDarkHero = ValueNotifier<bool>(true);

  double _lastSpyPixels = -999;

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
  void didUpdateWidget(covariant PortfolioHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSection != oldWidget.initialSection &&
        widget.initialSection != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToSection(widget.initialSection!);
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _activeSection.dispose();
    _scrollProgress.dispose();
    _overDarkHero.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final ScrollPosition pos = _scrollController.position;
    final double maxExtent = pos.maxScrollExtent;
    final double pixels = pos.pixels;

    // Cheap scalar update: repaints only the 2px progress bar.
    final double progress =
        maxExtent <= 0 ? 0 : (pixels / maxExtent).clamp(0.0, 1.0);
    if ((progress - _scrollProgress.value).abs() > 0.0025 ||
        progress == 0 ||
        progress == 1) {
      _scrollProgress.value = progress;
    }

    // Throttle render-box geometry queries to >= 20px deltas.
    if ((pixels - _lastSpyPixels).abs() < 20 && pixels > 4 && pixels < maxExtent - 4) {
      return;
    }
    _lastSpyPixels = pixels;

    // Theme-aware navbar: dark over Hero AND over the dark Contact/Footer band.
    bool overDark = true;
    final BuildContext? aboutCtx =
        _sectionKeys[PortfolioSectionId.about]?.currentContext;
    if (aboutCtx != null) {
      final RenderBox? box = aboutCtx.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        overDark =
            box.localToGlobal(Offset.zero).dy > AppSpacing.navBarHeight + 8;
      }
    }
    if (!overDark) {
      if (maxExtent > 0 && pixels >= maxExtent - 24) {
        overDark = true;
      } else {
        final BuildContext? contactCtx =
            _sectionKeys[PortfolioSectionId.contact]?.currentContext;
        if (contactCtx != null) {
          final RenderBox? box = contactCtx.findRenderObject() as RenderBox?;
          if (box != null && box.hasSize) {
            final double viewportHeight = MediaQuery.sizeOf(context).height;
            if (box.localToGlobal(Offset.zero).dy <= viewportHeight * 0.45) {
              overDark = true;
            }
          }
        }
      }
    }
    if (overDark != _overDarkHero.value) {
      _overDarkHero.value = overDark;
    }

    // Active section scroll-spy
    PortfolioSectionId current = PortfolioSectionId.home;
    for (final PortfolioSectionId id in PortfolioSectionId.values) {
      final BuildContext? ctx = _sectionKeys[id]?.currentContext;
      if (ctx == null) continue;
      final RenderBox? box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      if (box.localToGlobal(Offset.zero).dy <= AppSpacing.navBarHeight + 160) {
        current = id;
      }
    }
    if (current != _activeSection.value) {
      _activeSection.value = current;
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
            duration: const Duration(milliseconds: 420),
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
      duration: disableMotion ? Duration.zero : const Duration(milliseconds: 440),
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
              physics: const ClampingScrollPhysics(),
              child: Column(
                children: [
                  RepaintBoundary(
                    child: KeyedSubtree(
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
                  ),
                  RepaintBoundary(
                    child: KeyedSubtree(
                      key: _sectionKeys[PortfolioSectionId.about],
                      child: AboutSection(
                        profile: bundle.profile,
                        assets: bundle.assets,
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: KeyedSubtree(
                      key: _sectionKeys[PortfolioSectionId.experience],
                      child: ExperienceSection(
                        items: bundle.experience,
                        projects: bundle.projects,
                        experienceStartDate: bundle.profile.experienceStartDate,
                        onOpenProject: widget.onOpenProject,
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: KeyedSubtree(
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
                  ),
                  RepaintBoundary(
                    child: KeyedSubtree(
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
                  ),
                  RepaintBoundary(
                    child: KeyedSubtree(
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
                  ),
                  RepaintBoundary(
                    child: KeyedSubtree(
                      key: _sectionKeys[PortfolioSectionId.certifications],
                      child: CertificationsSection(
                        certifications: bundle.certifications,
                        assets: bundle.assets,
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: KeyedSubtree(
                      key: _sectionKeys[PortfolioSectionId.github],
                      child: GithubSection(
                        profileUrl: bundle.profile.githubUrl,
                        handle: bundle.profile.githubHandle,
                        repositories: bundle.githubRepos,
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: KeyedSubtree(
                      key: _sectionKeys[PortfolioSectionId.contact],
                      child: ContactSection(
                        profile: bundle.profile,
                        onDownloadResume: _downloadResume,
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: AppFooter(
                      profile: bundle.profile,
                      onNavigateTop: () =>
                          _scrollToSection(PortfolioSectionId.home),
                    ),
                  ),
                ],
              ),
            ),
            // Persistent theme-aware sticky top bar (isolated from page scroll rebuilds)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: PortfolioNavBar(
                profile: bundle.profile,
                activeSectionListenable: _activeSection,
                overDarkSurfaceListenable: _overDarkHero,
                scrollProgressListenable: _scrollProgress,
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
