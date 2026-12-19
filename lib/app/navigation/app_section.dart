import 'package:woolet/app/router/app_routes.dart';
import 'package:woolet/shared/icons/app_icons.dart';

/// The order here defines both the router branches and the bottom tabs.
enum AppSection {
  home(AppRoutes.home, 'Главная', AppIcons.house),
  analytics(AppRoutes.analytics, 'Аналитика', AppIcons.chartNoAxesCombined),
  accounts(AppRoutes.accounts, 'Счета', AppIcons.wallet),
  services(AppRoutes.services, 'Сервисы', AppIcons.goal);

  const AppSection(this.path, this.label, this.iconAsset);

  final String path;
  final String label;
  final String iconAsset;
}
