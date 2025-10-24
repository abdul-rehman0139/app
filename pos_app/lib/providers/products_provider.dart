import 'package:flutter/foundation.dart';

import '../models/product.dart';

class ProductsProvider with ChangeNotifier {
  final List<Product> _products = [];

  List<Product> get products => List.unmodifiable(_products);

  void loadMock() {
    _products
      ..clear()
      ..addAll([
        const Product(
          id: 'p1',
          name: 'Espresso',
          price: 2.50,
          sku: 'ESP-001',
          category: 'Beverages',
        ),
        const Product(
          id: 'p2',
          name: 'Cappuccino',
          price: 3.75,
          sku: 'CAP-002',
          category: 'Beverages',
        ),
        const Product(
          id: 'p3',
          name: 'Blueberry Muffin',
          price: 2.25,
          sku: 'MUF-101',
          category: 'Bakery',
        ),
        const Product(
          id: 'p4',
          name: 'Bagel',
          price: 1.75,
          sku: 'BAG-102',
          category: 'Bakery',
        ),
      ]);
    notifyListeners();
  }
}
