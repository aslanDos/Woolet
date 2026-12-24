/// All application route paths.
/// Never write route strings directly in pages/widgets.
abstract final class AppRoutes {
  // -------------- Auth --------------
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';

  // -------------- Main --------------
  static const budgets = '/budgets';
  static const budgetDetail = '/budgets/:id';
  static String budget(int id) => '$budgets/$id';
  static const String home = '/home';
  static const String analytics = '/analytics';
  static const String accounts = '/accounts';
  static const String services = '/services';
}
