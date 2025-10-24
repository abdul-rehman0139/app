import 'product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1})
      : assert(quantity > 0, 'Quantity must be positive');

  double get lineTotal => product.price * quantity;
}
