import 'package:flutter/material.dart';

import 'src/screens/login_screen.dart';
import 'src/screens/dashboard_screen.dart';
import 'src/screens/pos_screen.dart';
import 'src/screens/products_screen.dart';
import 'src/screens/edit_product_screen.dart';
import 'src/screens/customers_screen.dart';
import 'src/screens/reports_screen.dart';
import 'src/screens/settings_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String pos = '/pos';
  static const String products = '/products';
  static const String editProduct = '/products/edit';
  static const String customers = '/customers';
  static const String reports = '/reports';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
        login: (_) => const LoginScreen(),
        dashboard: (_) => const DashboardScreen(),
        pos: (_) => const POSScreen(),
        products: (_) => const ProductsScreen(),
        editProduct: (_) => const EditProductScreen(),
        customers: (_) => const CustomersScreen(),
        reports: (_) => const ReportsScreen(),
        settings: (_) => const SettingsScreen(),
      };
}
