import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_tile.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>().products;
    final cart = context.watch<CartProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search products...',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (query) {
                    // For demo, no search filter state; left as an exercise.
                  },
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: cart.items.isNotEmpty ? cart.clear : null,
                icon: const Icon(Icons.clear_all),
                label: const Text('Clear Cart'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: products.length,
            itemBuilder: (ctx, i) => ProductTile(product: products[i]),
          ),
        ),
      ],
    );
  }
}
