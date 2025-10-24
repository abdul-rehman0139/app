import 'cart_item.dart';

enum PaymentMethod { cash, card }

class Order {
  final String id;
  final DateTime createdAt;
  final List<CartItem> items;
  final PaymentMethod paymentMethod;
  final double paidAmount; // amount tendered

  Order({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.paymentMethod,
    required this.paidAmount,
  });

  double get subtotal => items.fold(0, (sum, it) => sum + it.lineTotal);
  double get tax => subtotal * 0.1; // 10% tax for demo
  double get total => subtotal + tax;
  double get changeDue => (paidAmount - total).clamp(0, double.infinity);
}
