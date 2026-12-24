import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/app/theme/app_theme_cubit.dart';
import 'package:woolet/features/account/cubit/accounts_cubit.dart';
import 'package:woolet/features/account/data/account_repository_impl.dart';
import 'package:woolet/features/account/data/datasource/account_local_data_source.dart';
import 'package:woolet/features/account/domain/account_repository.dart';
import 'package:woolet/features/budget/cubit/budgets_cubit.dart';
import 'package:woolet/features/budget/data/budget_repository_impl.dart';
import 'package:woolet/features/budget/data/datasource/budget_local_data_source.dart';
import 'package:woolet/features/budget/domain/budget_repository.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/features/category/data/category_repository_impl.dart';
import 'package:woolet/features/category/data/datasource/category_local_data_source.dart';
import 'package:woolet/features/category/domain/category_repository.dart';
import 'package:woolet/features/currency/cubit/currencies_cubit.dart';
import 'package:woolet/features/currency/data/currency_repository_impl.dart';
import 'package:woolet/features/currency/data/datasource/currency_local_data_source.dart';
import 'package:woolet/features/currency/domain/currency_repository.dart';
import 'package:woolet/features/transaction/cubit/transactions_cubit.dart';
import 'package:woolet/features/transaction/data/datasource/transaction_local_data_source.dart';
import 'package:woolet/features/transaction/data/transaction_repository_impl.dart';
import 'package:woolet/features/transaction/domain/transaction_repository.dart';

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
    ..registerLazySingleton<AccountRepository>(
      () => AccountRepositoryImpl(
        AccountLocalDataSource(
          getIt<AppDatabase>().accountDao,
          getIt<SharedPreferences>(),
        ),
      ),
    )
    ..registerLazySingleton<BudgetRepository>(
      () => BudgetRepositoryImpl(
        BudgetLocalDataSource(getIt<AppDatabase>().budgetDao),
      ),
    )
    ..registerLazySingleton<TransactionRepository>(
      () => TransactionRepositoryImpl(
        TransactionLocalDataSource(getIt<AppDatabase>().transactionDao),
      ),
    )
    ..registerLazySingleton<CurrencyRepository>(
      () => CurrencyRepositoryImpl(CurrencyLocalDataSource(rootBundle)),
    )
    ..registerLazySingleton<CategoryRepository>(
      () => CategoryRepositoryImpl(
        CategoryLocalDataSource(
          getIt<AppDatabase>().categoryDao,
          getIt<SharedPreferences>(),
        ),
      ),
    );

  // Each BlocProvider creates and closes its own Cubit.
  getIt
    ..registerFactory<AppThemeCubit>(
      () => AppThemeCubit(getIt<SharedPreferences>()),
    )
    ..registerFactory<AccountsCubit>(
      () => AccountsCubit(getIt<AccountRepository>()),
    )
    ..registerFactory<BudgetsCubit>(
      () => BudgetsCubit(getIt<BudgetRepository>()),
    )
    ..registerFactory<TransactionsCubit>(
      () => TransactionsCubit(getIt<TransactionRepository>()),
    )
    ..registerFactory<CurrenciesCubit>(
      () => CurrenciesCubit(getIt<CurrencyRepository>()),
    )
    ..registerFactory<CategoriesCubit>(
      () => CategoriesCubit(getIt<CategoryRepository>()),
    );
}
