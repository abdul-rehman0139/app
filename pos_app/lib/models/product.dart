class Product {
  final String id;
  final String name;
  final String? description;
  final String? imageAsset;
  final double price;
  final String sku;
  final String category;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.sku,
    required this.category,
    this.description,
    this.imageAsset,
  });
}
