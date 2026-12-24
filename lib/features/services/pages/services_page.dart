import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:woolet/app/router/app_routes.dart';
import 'package:woolet/app/theme/app_colors.dart';
import 'package:woolet/features/category/widgets/categories_sheet.dart';
import 'package:woolet/features/currency/widgets/currencies_sheet.dart';
import 'package:woolet/features/services/widgets/theme_sheet.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';
import 'package:woolet/shared/widgets/app_tab_header.dart';

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final status = AppStatusColors.of(context);

    Widget card(
      String title,
      String description,
      String iconAsset, {
      required Color tint,
      required Color background,
      VoidCallback? onTap,
    }) => AppCategoryCard.stacked(
      iconAsset: iconAsset,
      iconColor: tint,
      iconBackgroundColor: background,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium),
          const SizedBox(height: AppSpacings.space4),
          Text(description, style: text.bodySmall),
        ],
      ),
    );

    final cards = [
      card(
        'Категории',
        'Управляй категориями доходов и расходов',
        AppIcons.folder,
        tint: colors.tertiary,
        background: colors.secondaryContainer,
        onTap: () => showCategoriesSheet(context),
      ),
      card(
        'Валюты',
        'Смотри коды и символы валют',
        AppIcons.coins,
        tint: status.warning,
        background: status.warningBackground,
        onTap: () => showCurrenciesSheet(context),
      ),
      card(
        'Бюджеты',
        'Устанавливай лимиты на расходы',
        AppIcons.chartNoAxesColumnIncreasing,
        tint: status.success,
        background: status.successBackground,
        onTap: () => context.push(AppRoutes.budgets),
      ),
      card(
        'Цели',
        'Копи на важные покупки и мечты',
        AppIcons.flag,
        tint: colors.onErrorContainer,
        background: colors.errorContainer,
      ),
      card(
        'Тема',
        'Светлая, тёмная и другие варианты оформления',
        AppIcons.palette,
        tint: colors.onTertiaryContainer,
        background: colors.tertiaryContainer,
        onTap: () => showThemeSheet(context),
      ),
      card(
        'Уведомления',
        'Напоминания, платежи и важные события',
        AppIcons.bell,
        tint: colors.tertiary,
        background: colors.secondaryContainer,
      ),
      card(
        'Синхронизация',
        'Сохраняй данные на всех устройствах',
        AppIcons.refreshCw,
        tint: status.info,
        background: status.infoBackground,
      ),
      card(
        'Данные',
        'Экспорт, импорт и резервные копии',
        AppIcons.database,
        tint: colors.onSurfaceVariant,
        background: colors.surfaceContainer,
      ),
    ];

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const AppTabHeader(title: 'Сервисы'),
          const SizedBox(height: AppSpacings.space24),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacings.space16,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final scaledTitle = MediaQuery.textScalerOf(context)
                      .scale(16);
                  final minColumnWidth = AppSizes.size134 * (scaledTitle / 16);
                  final columns =
                      constraints.maxWidth >=
                          2 * minColumnWidth + AppSpacings.space12
                      ? 2
                      : 1;

                  return CustomScrollView(
                    slivers: [
                      SliverList.list(
                        children: [
                          for (
                            var index = 0;
                            index < cards.length;
                            index += columns
                          ) ...[
                            if (index > 0)
                              const SizedBox(height: AppSpacings.space12),
                            if (columns == 1)
                              cards[index]
                            else
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: cards[index]),
                                    const SizedBox(width: AppSpacings.space12),
                                    Expanded(
                                      child: index + 1 < cards.length
                                          ? cards[index + 1]
                                          : const SizedBox.shrink(),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ],
                      ),
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacings.space24,
                            ),
                            child: _ServicesFooter(),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServicesFooter extends StatefulWidget {
  const _ServicesFooter();

  @override
  State<_ServicesFooter> createState() => _ServicesFooterState();
}

class _ServicesFooterState extends State<_ServicesFooter> {
  final _packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) => FutureBuilder<PackageInfo>(
    future: _packageInfo,
    builder: (context, snapshot) {
      final version = snapshot.data?.version;
      return Text(
        version == null || version.isEmpty ? 'Woolet' : 'Woolet · $version',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      );
    },
  );
}
