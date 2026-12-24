import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';
import 'package:woolet/shared/widgets/app_grouped_section.dart';

void main() {
  testWidgets('divider aligns with labels and each row handles its own tap', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppGroupedSection(
            children: [
              for (final label in ['One', 'Two'])
                AppCategoryCard.row(
                  iconAsset: AppIcons.check,
                  onTap: () => selected = label,
                  child: Text(label),
                ),
            ],
          ),
        ),
      ),
    );
    final divider = tester.widget<Divider>(find.byType(Divider));
    expect(divider.indent, tester.getTopLeft(find.text('One')).dx);
    await tester.tap(find.text('Two'));
    expect(selected, 'Two');
  });

  testWidgets('only outer corners round as the list shrinks', (tester) async {
    const radius = Radius.circular(AppRadiuses.radius18);
    for (final count in [3, 1]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView.builder(
              itemCount: count,
              itemBuilder: (_, index) => AppGroupedItem(
                index: index,
                count: count,
                child: Text('$index'),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(Divider), findsNWidgets(count - 1));
      final surfaces = tester.widgetList<Material>(
        find.descendant(
          of: find.byType(AppGroupedItem),
          matching: find.byType(Material),
        ),
      );
      expect(
        surfaces.map((surface) => surface.borderRadius),
        count == 1
            ? [const BorderRadius.all(radius)]
            : [
                const BorderRadius.vertical(top: radius),
                BorderRadius.zero,
                const BorderRadius.vertical(bottom: radius),
              ],
      );
    }
  });
}
