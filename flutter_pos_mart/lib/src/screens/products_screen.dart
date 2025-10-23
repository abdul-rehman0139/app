import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../db/app_database.dart';
import '../models/product.dart';
import '../../routes.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Product> _products = [];
  bool _loading = false;
  String _query = '';

  Future<void> _load() async {
    setState(() => _loading = true);
    final db = context.read<AppDatabase>();
    _products = await db.listProducts(query: _query);
    setState(() => _loading = false);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.editProduct).then((_) => _load()),
            icon: const Icon(Icons.add),
            tooltip: 'Add Product',
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search products...'),
              onChanged: (v) {
                _query = v;
                _load();
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.separated(
                      itemCount: _products.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final p = _products[index];
                        return ListTile(
                          title: Text(p.name),
                          subtitle: Text('SKU: ${p.sku} • Stock: ${p.stock}'),
                          trailing: Text(p.price.toStringAsFixed(2)),
                          onTap: () => Navigator.of(context).pushNamed(AppRoutes.editProduct, arguments: p).then((_) => _load()),
                        );
                      },
                    ),
                  ),
          )
        ],
      ),
    );
  }
}
