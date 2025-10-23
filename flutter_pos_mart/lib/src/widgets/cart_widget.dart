import 'package:flutter/material.dart';

import '../models/sale.dart';

class CartWidget extends StatelessWidget {
  final List<SaleItem> items;
  final double discount;
  final double taxRate;
  final void Function(int index)? onIncrement;
  final void Function(int index)? onDecrement;
  final void Function(int index)? onRemove;

  const CartWidget({
    super.key,
    required this.items,
    this.discount = 0,
    this.taxRate = 0,
    this.onIncrement,
    this.onDecrement,
    this.onRemove,
  });

  double get subtotal => items.fold(0, (s, i) => s + i.subtotal);
  double get tax => (subtotal - discount) * taxRate;
  double get total => subtotal - discount + tax;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final i = items[index];
              return ListTile(
                title: Text(i.productName),
                subtitle: Text('${i.quantity} x ${i.unitPrice.toStringAsFixed(2)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(onPressed: onDecrement == null ? null : () => onDecrement!(index), icon: const Icon(Icons.remove_circle_outline)),
                    IconButton(onPressed: onIncrement == null ? null : () => onIncrement!(index), icon: const Icon(Icons.add_circle_outline)),
                    const SizedBox(width: 8),
                    Text(i.subtotal.toStringAsFixed(2)),
                    IconButton(onPressed: onRemove == null ? null : () => onRemove!(index), icon: const Icon(Icons.delete_outline)),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              _row('Subtotal', subtotal),
              _row('Discount', -discount),
              _row('Tax', tax),
              const Divider(),
              _row('Total', total, bold: true),
            ],
          ),
        )
      ],
    );
  }

  Widget _row(String label, double value, {bool bold = false}) {
    final style = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value.toStringAsFixed(2), style: style)],
    );
  }
}
