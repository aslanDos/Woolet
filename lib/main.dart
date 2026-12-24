import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/app/dependency_injection.dart';
import 'package:woolet/app/router/app_router.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/app/theme/app_theme_cubit.dart';
import 'package:woolet/features/account/cubit/accounts_cubit.dart';
import 'package:woolet/features/budget/cubit/budgets_cubit.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/features/currency/cubit/currencies_cubit.dart';
import 'package:woolet/features/transaction/cubit/transactions_cubit.dart';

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
  await dependencyInjection();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AppThemeCubit>()),
        BlocProvider(create: (_) => getIt<AccountsCubit>()),
        BlocProvider(create: (_) => getIt<CategoriesCubit>()),
        BlocProvider(create: (_) => getIt<CurrenciesCubit>()),
        BlocProvider(create: (_) => getIt<BudgetsCubit>()),
        BlocProvider(create: (_) => getIt<TransactionsCubit>()),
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
