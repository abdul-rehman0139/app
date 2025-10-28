class SaleItem {
  final int productId;
  final String productName;
  final double unitPrice;
  final int quantity;

  const SaleItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
  });

  double get subtotal => unitPrice * quantity;

  Map<String, dynamic> toMap() => {
        'product_id': productId,
        'product_name': productName,
        'unit_price': unitPrice,
        'quantity': quantity,
      };

  static SaleItem fromMap(Map<String, dynamic> map) => SaleItem(
        productId: map['product_id'] as int,
        productName: map['product_name'] as String,
        unitPrice: (map['unit_price'] as num).toDouble(),
        quantity: map['quantity'] as int,
      );
}

class Sale {
  final int? id;
  final int? customerId;
  final DateTime createdAt;
  final List<SaleItem> items;
  final double discount;
  final double taxRate;
  final double paidAmount;

  const Sale({
    this.id,
    this.customerId,
    required this.createdAt,
    required this.items,
    this.discount = 0,
    this.taxRate = 0,
    this.paidAmount = 0,
  });

  double get subtotal => items.fold(0, (sum, i) => sum + i.subtotal);
  double get tax => (subtotal - discount) * taxRate;
  double get total => subtotal - discount + tax;
  double get change => paidAmount - total;

  Map<String, dynamic> toMap() => {
        'id': id,
        'customer_id': customerId,
        'created_at': createdAt.toIso8601String(),
        'discount': discount,
        'tax_rate': taxRate,
        'paid_amount': paidAmount,
      };

  static Sale fromMap(Map<String, dynamic> map, List<SaleItem> items) => Sale(
        id: map['id'] as int?,
        customerId: map['customer_id'] as int?,
        createdAt: DateTime.parse(map['created_at'] as String),
        items: items,
        discount: (map['discount'] as num).toDouble(),
        taxRate: (map['tax_rate'] as num).toDouble(),
        paidAmount: (map['paid_amount'] as num).toDouble(),
      );
}
