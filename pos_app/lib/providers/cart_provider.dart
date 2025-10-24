import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _productIdToItem = {};

  List<CartItem> get items => _productIdToItem.values.toList(growable: false);

  int get totalQuantity => _productIdToItem.values.fold(0, (sum, it) => sum + it.quantity);

  double get subtotal => _productIdToItem.values
      .fold(0.0, (sum, it) => sum + it.product.price * it.quantity);

  double get tax => subtotal * 0.1; // demo tax
  double get total => subtotal + tax;

  void add(Product product) {
    final existing = _productIdToItem[product.id];
    if (existing == null) {
      _productIdToItem[product.id] = CartItem(product: product, quantity: 1);
    } else {
      existing.quantity += 1;
    }
    notifyListeners();
  }

  void decrement(String productId) {
    final existing = _productIdToItem[productId];
    if (existing == null) return;
    if (existing.quantity > 1) {
      existing.quantity -= 1;
    } else {
      _productIdToItem.remove(productId);
    }
    notifyListeners();
  }

  void remove(String productId) {
    _productIdToItem.remove(productId);
    notifyListeners();
  }

  void clear() {
    _productIdToItem.clear();
    notifyListeners();
  }
}
