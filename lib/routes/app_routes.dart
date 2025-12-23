import 'package:flutter/material.dart';

import '../screens/products/products_list_page.dart';
import '../screens/placeholders/dashboard_placeholder_page.dart';
import '../screens/placeholders/scan_placeholder_page.dart';
import '../screens/placeholders/stats_placeholder_page.dart';

class AppRoutes {
  static const dashboard = '/dashboard';
  static const products = '/products';
  static const scan = '/scan';
  static const stats = '/stats';

  static Map<String, WidgetBuilder> get routes => {
        dashboard: (_) => const DashboardPlaceholderPage(),
        products: (_) => const ProductsListPage(),
        scan: (_) => const ScanPlaceholderPage(),
        stats: (_) => const StatsPlaceholderPage(),
      };
}
