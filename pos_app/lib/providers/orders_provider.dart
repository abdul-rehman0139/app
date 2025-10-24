import 'package:flutter/foundation.dart';

import '../models/order.dart';
import '../models/cart_item.dart';

class OrdersProvider with ChangeNotifier {
  final List<Order> _orders = [];

  List<Order> get orders => List.unmodifiable(_orders);

  void addOrder({required List<CartItem> items, required PaymentMethod method, required double paidAmount}) {
    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      items: items.map((e) => CartItem(product: e.product, quantity: e.quantity)).toList(),
      paymentMethod: method,
      paidAmount: paidAmount,
    );
    _orders.insert(0, order);
    notifyListeners();
  }
}
