import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:woolet/app/router/app_page.dart';
import 'package:woolet/app/theme/app_theme.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('push and pop slide both pages on $platform', (tester) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (_, state) =>
                appPage(state, const Scaffold(body: Text('List'))),
          ),
          GoRoute(
            path: '/detail',
            pageBuilder: (_, state) =>
                appPage(state, const Scaffold(body: Text('Detail'))),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light().copyWith(platform: platform),
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
      router.push<void>('/detail');
      await tester.pumpAndSettle(const Duration(milliseconds: 16));
      expect(tester.getTopLeft(find.text('Detail')).dx, 0);
      final route = ModalRoute.of(tester.element(find.text('Detail')))!;
      expect(route.transitionDuration, const Duration(milliseconds: 300));
      expect(
        route.reverseTransitionDuration,
        const Duration(milliseconds: 300),
      );
      router.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        tester.getTopLeft(find.text('Detail')).dx,
        inExclusiveRange(40, 800),
      );
      expect(tester.getTopLeft(find.text('List')).dx, lessThan(-10));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('List')).dx, 0);
      router.push<void>('/detail');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester.getTopLeft(find.text('Detail')).dx,
        inExclusiveRange(40, 800),
      );
      expect(tester.getTopLeft(find.text('List')).dx, lessThan(-10));
      await tester.pumpAndSettle();
      if (platform == TargetPlatform.android) {
        Future<void> gesture(String method, double progress) async {
          final message = const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, {
              'touchOffset': [5.0, 300.0],
              'progress': progress,
              'swipeEdge': 0,
            }),
          );
          await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
            'flutter/backgesture',
            message,
            (_) {},
          );
          await tester.pump();
        }

        for (final commit in [false, true]) {
          await gesture('startBackGesture', 0);
          await gesture('updateBackGestureProgress', .5);
          expect(tester.getTopLeft(find.text('Detail')).dx, closeTo(400, 1));
          await gesture(commit ? 'commitBackGesture' : 'cancelBackGesture', .5);
          await tester.pumpAndSettle();
          expect(
            tester.getTopLeft(find.text(commit ? 'List' : 'Detail')).dx,
            0,
          );
        }
      } else {
        await tester.dragFrom(const Offset(1, 300), const Offset(650, 0));
        await tester.pumpAndSettle();
        expect(find.text('Detail'), findsNothing);
      }
    });
  }
}
