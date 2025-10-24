import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/orders_provider.dart';
import '../utils/currency.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>().orders;

    if (orders.isEmpty) {
      return const Center(child: Text('No orders yet.'));
    }

    return ListView.separated(
      itemCount: orders.length,
      separatorBuilder: (_, __) => const Divider(height: 0),
      itemBuilder: (ctx, i) {
        final order = orders[i];
        return ListTile(
          leading: const Icon(Icons.receipt_long_outlined),
          title: Text('Order #${order.id}'),
          subtitle: Text('${order.items.length} item(s) • ${order.paymentMethod.name.toUpperCase()}'),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(CurrencyFormatter.format(order.total)),
              const SizedBox(height: 2),
              Text(
                '${order.createdAt.toLocal()}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}
