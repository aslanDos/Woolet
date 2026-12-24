import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:woolet/app/router/app_routes.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/features/auth/pages/splash_page.dart';

void main() {
  for (final reduced in [false, true]) {
    testWidgets('opens home once on narrow screens, reduced motion: $reduced', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: AppRoutes.splash,
            builder: (_, _) => const SplashPage(),
          ),
          GoRoute(path: AppRoutes.home, builder: (_, _) => const Text('Home')),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: reduced ? AppTheme.dark() : AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
            child: child!,
          ),
        ),
      );
      await tester.pump();
      if (!reduced) {
        await tester.pump(const Duration(milliseconds: 700));
        expect(find.text('Woolet'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 420));
      }
      await tester.pump();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);
      expect(router.canPop(), isFalse);
    });
  }
}
