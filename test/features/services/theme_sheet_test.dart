import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/app/theme/app_theme_cubit.dart';
import 'package:woolet/features/services/pages/services_page.dart';
import 'package:woolet/shared/widgets/app_form_sheet.dart';

void main() {
  testWidgets('services switches and restores the selected theme', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final platform = tester.binding.platformDispatcher;
    addTearDown(platform.clearPlatformBrightnessTestValue);
    platform.platformBrightnessTestValue = Brightness.light;
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final cubit = AppThemeCubit(preferences);
    addTearDown(cubit.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: BlocBuilder<AppThemeCubit, ThemeMode>(
          builder: (_, mode) => MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: mode,
            home: const Scaffold(body: ServicesPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Brightness brightness() =>
        Theme.of(tester.element(find.byType(ServicesPage))).brightness;

    Future<void> choose(String label, ThemeMode mode) async {
      await tester.tap(find.text('Тема'));
      await tester.pumpAndSettle();
      final sheet = find.byType(AppFormSheet);
      expect(tester.getSize(sheet).height, lessThan(400));
      for (final option in ['Системная', 'Светлая', 'Тёмная']) {
        expect(find.text(option), findsOneWidget);
      }
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(cubit.state, mode);
      final restored = AppThemeCubit(preferences);
      expect(restored.state, mode);
      await restored.close();
    }

    await choose('Тёмная', ThemeMode.dark);
    expect(brightness(), Brightness.dark);
    await choose('Светлая', ThemeMode.light);
    expect(brightness(), Brightness.light);
    await choose('Системная', ThemeMode.system);
    platform.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
  });
}
