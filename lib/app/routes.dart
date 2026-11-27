/// Route paths used across the app.
abstract final class AppRoutes {
  static const splash = '/';
  static const home = '/home';
  static const transactions = '/transactions';
  static const insights = '/insights';
  static const settings = '/settings';
  static const categoriesSegment = 'categories';
  static const categories = '$settings/$categoriesSegment';
}
