import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/repositories/portfolio_repository.dart';
import '../../features/home/controllers/portfolio_controller.dart';
import '../../features/home/views/portfolio_home_page.dart';
import '../../features/project_details/views/project_detail_page.dart';
import '../../shared/widgets/primary_button.dart';
import '../constants/section_ids.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Creates the declarative `GoRouter` using Flutter's default hash URL strategy
/// so GitHub Pages project URLs (`/portfolio/#/projects/serviceworks`) refresh
/// cleanly with HTTP 200 and zero console 404 errors.
GoRouter createPortfolioRouter({
  required PortfolioController controller,
  required PortfolioBundle bundle,
  String? initialLocation,
}) {
  return GoRouter(
    initialLocation: (initialLocation != null && initialLocation.isNotEmpty)
        ? initialLocation
        : null,
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) {
          final PortfolioSectionId? section =
              PortfolioSectionId.fromSlug(state.uri.queryParameters['section']);
          return PortfolioHomePage(
            controller: controller,
            bundle: bundle,
            initialSection: section,
            onOpenProject: (id) => context.go('/projects/$id'),
          );
        },
      ),
      GoRoute(
        path: '/projects/:id',
        name: 'project-detail',
        pageBuilder: (context, state) {
          final String id = state.pathParameters['id'] ?? '';
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: ProjectDetailPage(
              bundle: bundle,
              projectId: id,
              onBackHome: () => context.go('/?section=projects'),
              onOpenProject: (nextId) => context.go('/projects/$nextId'),
            ),
            transitionsBuilder: (context, animation, _, child) {
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                ),
                child: child,
              );
            },
          );
        },
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        backgroundColor: AppColors.lightBg,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Page not found',
                  style: AppTypography.sectionTitle(
                    MediaQuery.sizeOf(context).width,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'The requested route "${state.uri}" could not be found.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body(),
                ),
                const SizedBox(height: 20),
                PortfolioButton(
                  label: 'Return Home',
                  icon: Icons.home_outlined,
                  onPressed: () => context.go('/'),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
