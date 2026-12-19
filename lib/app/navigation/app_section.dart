import 'package:woolet/app/router/app_routes.dart';
import 'package:woolet/shared/icons/app_icons.dart';

/// The order here defines both the router branches and the bottom tabs.
enum AppSection {
  home(AppRoutes.home, 'Home', AppIcons.house),
  analytics(AppRoutes.analytics, 'Analytics', AppIcons.chartNoAxesCombined),
  accounts(AppRoutes.accounts, 'Accounts', AppIcons.wallet),
  services(AppRoutes.services, 'Services', AppIcons.blocks);

  const AppSection(this.path, this.label, this.iconAsset);

  final String path;
  final String label;
  final String iconAsset;
}
