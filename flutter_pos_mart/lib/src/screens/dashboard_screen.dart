import 'package:flutter/material.dart';

import '../../routes.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          _tile(context, Icons.point_of_sale, 'POS', AppRoutes.pos),
          _tile(context, Icons.inventory_2, 'Products', AppRoutes.products),
          _tile(context, Icons.people_alt, 'Customers', AppRoutes.customers),
          _tile(context, Icons.bar_chart, 'Reports', AppRoutes.reports),
          _tile(context, Icons.settings, 'Settings', AppRoutes.settings),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, String route) {
    return InkWell(
      onTap: () => Navigator.of(context).pushNamed(route),
      child: Card(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [Icon(icon, size: 42), const SizedBox(height: 8), Text(label)],
          ),
        ),
      ),
    );
  }
}
