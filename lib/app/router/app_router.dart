import 'package:go_router/go_router.dart';
import 'package:woolet/app/navigation/app_section.dart';
import 'package:woolet/app/navigation/app_shell.dart';
import 'package:woolet/app/router/app_page.dart';
import 'package:woolet/app/router/app_routes.dart';
import 'package:woolet/features/account/pages/accounts_page.dart';
import 'package:woolet/features/analytics/pages/analytics_page.dart';
import 'package:woolet/features/auth/pages/splash_page.dart';
import 'package:woolet/features/budget/pages/budget_detail_page.dart';
import 'package:woolet/features/budget/pages/budgets_page.dart';
import 'package:woolet/features/home/pages/home_page.dart';
import 'package:woolet/features/services/pages/services_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      name: 'splash',
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.budgets,
      pageBuilder: (_, state) => appPage(state, const BudgetsPage()),
    ),
    GoRoute(
      path: AppRoutes.budgetDetail,
      pageBuilder: (_, state) => appPage(
        state,
        BudgetDetailPage(id: int.tryParse(state.pathParameters['id']!) ?? -1),
      ),
    ),
    StatefulShellRoute(
      navigatorContainerBuilder: (context, shell, children) =>
          AppTabStack(index: shell.currentIndex, children: children),
      pageBuilder: (context, state, navigationShell) =>
          appPage(state, AppShell(navigationShell: navigationShell)),
      branches: [
        for (final section in AppSection.values)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: section.path,
                name: section.name,
                builder: (context, state) => switch (section) {
                  AppSection.home => const HomePage(),
                  AppSection.analytics => const AnalyticsPage(),
                  AppSection.accounts => const AccountsPage(),
                  AppSection.services => const ServicesPage(),
                },
              ),
            ],
          ),
      ],
    ),
  ],
);
