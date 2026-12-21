import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/app/router/app_router.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/app/theme/app_theme_cubit.dart';
import 'package:woolet/features/account/state/accounts_cubit.dart';
import 'package:woolet/features/category/data/drift_category_repository.dart';
import 'package:woolet/features/category/state/categories_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/manrope/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Manrope'], license);
  });
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/icons/lucide/LICENSE');
    yield LicenseEntryWithLineBreaks(['Lucide'], license);
  });
  final preferences = await SharedPreferences.getInstance();

  final database = AppDatabase();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AppThemeCubit(preferences)),
        BlocProvider(create: (_) => AccountsCubit(preferences)),
        BlocProvider(
          create: (_) =>
              CategoriesCubit(DriftCategoryRepository(database, preferences)),
        ),
      ],
      child: const WooletApp(),
    ),
  );
}

class WooletApp extends StatelessWidget {
  const WooletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppThemeCubit, ThemeMode>(
      builder: (context, mode) => MaterialApp.router(
        title: 'Woolet',
        debugShowCheckedModeBanner: false,
        routerConfig: appRouter,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
      ),
    );
  }
}
