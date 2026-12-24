import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:woolet/app/navigation/app_shell.dart';

void main() {
  Future<void> showTab(
    WidgetTester tester,
    int index, {
    bool reduced = false,
  }) => tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: AppTabStack(
          index: index,
          children: const [
            Material(child: TextField()),
            Text('Second'),
            Text('Third'),
          ],
        ),
      ),
    ),
  );

  testWidgets('slides directly in both directions and retains form state', (
    tester,
  ) async {
    await showTab(tester, 0);
    final first = find.byType(TextField);
    final third = find.text('Third');
    final width = tester.getSize(first).width;
    await tester.enterText(first, 'draft');
    await showTab(tester, 2);
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('Second'), findsNothing);
    expect(tester.getTopLeft(first).dx, inExclusiveRange(-width, 0));
    expect(
      tester.getTopRight(first).dx,
      closeTo(tester.getTopLeft(third).dx, .01),
    );
    await tester.pump(const Duration(milliseconds: 160));
    expect(first, findsNothing);
    expect(tester.getTopLeft(third).dx, 0);
    await showTab(tester, 0);
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getTopLeft(first).dx, inExclusiveRange(-width, 0));
    expect(
      tester.getTopRight(first).dx,
      closeTo(tester.getTopLeft(third).dx, .01),
    );
    await tester.pumpAndSettle();
    expect(find.text('draft'), findsOneWidget);
    expect(tester.getTopLeft(first).dx, 0);
  });

  testWidgets('rapid taps keep the slide continuous and reach the last tab', (
    tester,
  ) async {
    await showTab(tester, 0);
    await showTab(tester, 1);
    await tester.pump(const Duration(milliseconds: 30));
    final second = find.text('Second');
    final before = tester.getTopLeft(second);
    await showTab(tester, 2);
    expect(tester.getTopLeft(second), before);
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Third'), findsOneWidget);
    await showTab(tester, 1);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(second).dx, 0);
    expect(find.text('Third'), findsNothing);
  });

  testWidgets(
    'reduced motion finishes an active transition and skips the next',
    (tester) async {
      await showTab(tester, 0);
      await showTab(tester, 1);
      await tester.pump(const Duration(milliseconds: 30));
      await showTab(tester, 1, reduced: true);
      expect(find.byType(TextField), findsNothing);
      expect(tester.getTopLeft(find.text('Second')).dx, 0);
      await showTab(tester, 2, reduced: true);
      expect(find.text('Second'), findsNothing);
      expect(tester.getTopLeft(find.text('Third')).dx, 0);
    },
  );
}
