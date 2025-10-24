import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import '../models/order.dart';
import '../widgets/cart_item_tile.dart';
import '../utils/currency.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  PaymentMethod _method = PaymentMethod.cash;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: cart.items.length,
            itemBuilder: (ctx, i) => CartItemTile(item: cart.items[i]),
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal'),
                  Text(CurrencyFormatter.format(cart.subtotal)),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tax (10%)'),
                  Text(CurrencyFormatter.format(cart.tax)),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total', style: Theme.of(context).textTheme.titleMedium),
                  Text(CurrencyFormatter.format(cart.total),
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Payment:'),
                  const SizedBox(width: 12),
                  SegmentedButton<PaymentMethod>(
                    segments: const [
                      ButtonSegment(value: PaymentMethod.cash, label: Text('Cash'), icon: Icon(Icons.payments_outlined)),
                      ButtonSegment(value: PaymentMethod.card, label: Text('Card'), icon: Icon(Icons.credit_card_outlined)),
                    ],
                    selected: {_method},
                    onSelectionChanged: (s) => setState(() => _method = s.first),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: cart.items.isEmpty
                          ? null
                          : () async {
                              final paid = await _promptPaidAmount(context, cart.total);
                              if (paid == null) return;
                              if (mounted) {
                                context.read<OrdersProvider>().addOrder(
                                      items: cart.items,
                                      method: _method,
                                      paidAmount: paid,
                                    );
                                cart.clear();
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Order placed.')),
                                  );
                                }
                              }
                            },
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Checkout'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<double?> _promptPaidAmount(BuildContext context, double total) async {
    final controller = TextEditingController(text: total.toStringAsFixed(2));
    return showDialog<double>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Enter Amount Tendered'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(hintText: CurrencyFormatter.format(total)),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final value = double.tryParse(controller.text.trim());
                if (value == null) return;
                Navigator.of(ctx).pop(value);
              },
              child: const Text('OK'),
            )
          ],
        );
      },
    );
  }
}
