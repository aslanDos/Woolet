import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:woolet/app/navigation/app_section.dart';
import 'package:woolet/app/navigation/app_shell.dart';
import 'package:woolet/app/router/app_routes.dart';
import 'package:woolet/features/auth/pages/splash_page.dart';

final GoRouter appRouter = GoRouter(
  // Open the main shell while the authentication startup flow is pending.
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      name: 'splash',
      builder: (context, state) => const SplashPage(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        for (final section in AppSection.values)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: section.path,
                name: section.name,
                builder: (context, state) => _SectionPage(section: section),
              ),
            ],
          ),
      ],
    ),
  ],
);

/// Temporary root content. Replace each branch with its feature page.
class _SectionPage extends StatelessWidget {
  const _SectionPage({required this.section});

  final AppSection section;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(
          section.label,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
