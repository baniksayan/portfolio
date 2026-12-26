import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_typography.dart';
import 'data/repositories/portfolio_repository.dart';
import 'features/home/controllers/portfolio_controller.dart';
import 'shared/widgets/primary_button.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    PortfolioApp(
      repository: PortfolioRepository(),
    ),
  );
}

/// Root widget that loads JSON configuration and wires declarative routing.
class PortfolioApp extends StatefulWidget {
  const PortfolioApp({
    super.key,
    required this.repository,
  });

  final PortfolioRepository repository;

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  late final PortfolioController _controller;
  late final String _capturedInitialRoute;
  GoRouter? _router;

  @override
  void initState() {
    super.initState();
    final String raw = WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    _capturedInitialRoute = (raw.isEmpty || raw == '/') ? '/' : raw;
    _controller = PortfolioController(repository: widget.repository);
    _controller.addListener(_handleDataChange);
    _controller.load();
  }

  void _handleDataChange() {
    final PortfolioBundle? bundle = _controller.bundle;
    if (bundle != null && _router == null && mounted) {
      setState(() {
        _router = createPortfolioRouter(
          controller: _controller,
          bundle: bundle,
          initialLocation: _capturedInitialRoute,
        );
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleDataChange);
    _router?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GoRouter? router = _router;
    if (router != null) {
      return MaterialApp.router(
        title: 'Sayan Banik | Flutter Developer & UI/UX Engineer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: router,
      );
    }

    return Theme(
      data: AppTheme.light(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Material(
          color: AppColors.darkBg,
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              if (_controller.error != null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.electricBlueLight,
                          size: 40,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Unable to load portfolio data',
                          style: AppTypography.cardTitle(dark: true, size: 20),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please check the JSON files under assets/data/ and try again.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySmall(dark: true),
                        ),
                        const SizedBox(height: 20),
                        PortfolioButton(
                          label: 'Retry',
                          icon: Icons.refresh_rounded,
                          onPressed: () => _controller.load(forceRefresh: true),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: AppColors.accentGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'SB',
                        style: AppTypography.monoLabel(
                          dark: true,
                          color: Colors.white,
                          size: 17,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const SizedBox(
                      width: 140,
                      child: LinearProgressIndicator(
                        minHeight: 2,
                        color: AppColors.electricBlueLight,
                        backgroundColor: AppColors.darkBorder,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
