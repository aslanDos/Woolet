import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/app/theme/app_theme_cubit.dart';
import 'package:woolet/features/account/state/accounts_cubit.dart';
import 'package:woolet/features/category/data/drift_category_repository.dart';
import 'package:woolet/features/category/domain/category_repository.dart';
import 'package:woolet/features/category/state/categories_cubit.dart';

final getIt = GetIt.instance;

/// Registers shared services and Cubit factories before the app starts.
Future<void> dependencyInjection() async {
  final preferences = await SharedPreferences.getInstance();

  getIt
    ..registerSingleton<SharedPreferences>(preferences)
    ..registerLazySingleton<AppDatabase>(
      AppDatabase.new,
      dispose: (database) => database.close(),
    )
    ..registerLazySingleton<CategoryRepository>(
      () => DriftCategoryRepository(
        getIt<AppDatabase>(),
        getIt<SharedPreferences>(),
      ),
    );

  // Each BlocProvider creates and closes its own Cubit.
  getIt
    ..registerFactory<AppThemeCubit>(
      () => AppThemeCubit(getIt<SharedPreferences>()),
    )
    ..registerFactory<AccountsCubit>(
      () => AccountsCubit(getIt<SharedPreferences>()),
    )
    ..registerFactory<CategoriesCubit>(
      () => CategoriesCubit(getIt<CategoryRepository>()),
    );
}
