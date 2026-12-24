import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/presentation/category_style.dart';
import 'package:woolet/features/category/widgets/category_form_sheet.dart';
import 'package:woolet/shared/widgets/app_icon_picker.dart';

void main() {
  testWidgets('category icon keys are unique and all SVGs load', (
    tester,
  ) async {
    final keys = <String>{};
    for (final group in categoryIconGroups.values) {
      expect(group, isNotEmpty);
      for (final entry in group.entries) {
        expect(keys.add(entry.key), isTrue, reason: entry.key);
        await tester.runAsync(
          () => SvgAssetLoader(entry.value.asset).loadBytes(null),
        );
      }
    }
  });

  testWidgets(
    'mixed group sizes use at most three rows and only highlight the selection',
    (tester) async {
      final options = categoryIcons.entries.take(14).toList();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppIconPicker(
              groups: {
                'Small': Map.fromEntries(options.take(2)),
                'Large': Map.fromEntries(options.skip(2)),
              },
              selected: 'utensils',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final centers = options
          .skip(2)
          .map((e) => tester.getCenter(find.byTooltip(e.value.label)));
      expect(centers.map((p) => p.dy).toSet(), hasLength(3));
      expect(centers.map((p) => p.dx).toSet(), hasLength(4));
      Color? background(String label) => tester
          .widget<Material>(
            find.descendant(
              of: find.byTooltip(label),
              matching: find.byType(Material),
            ),
          )
          .color;
      expect(background('Еда'), isNot(Colors.transparent));
      expect(background('Кофе'), Colors.transparent);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('long headings fit with enlarged text', (tester) async {
    const title = 'Образование и профессиональное развитие';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: AppIconPicker(
              groups: {title: categoryIconGroups.values.first},
              selected: 'utensils',
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(title), findsOneWidget);
    expect(find.byTooltip('Готовка').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('three rows on a narrow screen, scrolling keeps the selection', (
    tester,
  ) async {
    final changes = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SizedBox(
            width: 280,
            child: AppIconPicker(
              groups: categoryIconGroups,
              selected: 'utensils',
              onChanged: changes.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final rows = categoryIconGroups.values.first.values
        .map((icon) => tester.getCenter(find.byTooltip(icon.label)).dy)
        .toSet();
    expect(rows, hasLength(3));
    await tester.tap(find.byTooltip('Еда'));
    await tester.drag(find.text('Еда и напитки'), const Offset(-180, 0));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    await tester.tap(find.byTooltip('Автобус'));
    expect(changes, ['bus']);
  });

  testWidgets('editing reveals the last group and saves a new icon', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    CategoryDetails? saved;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: CategoryFormSheet(
            type: CategoryType.expenses,
            category: const Category(
              id: 'sample',
              type: CategoryType.expenses,
              name: 'Расходы на связь',
              iconKey: 'ellipsis',
              colorKey: 'orange',
            ),
            onSave: (details) async {
              saved = details;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Другое').hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Интернет'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(saved?.iconKey, 'wifi');
  });
}
