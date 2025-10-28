import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../db/app_database.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../services/printer_service.dart';
import '../services/barcode_service.dart';
import '../widgets/cart_widget.dart';
import '../widgets/product_tile.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({super.key});

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  final List<SaleItem> _items = [];
  final TextEditingController _searchCtrl = TextEditingController();
  List<Product> _products = [];
  bool _loading = false;
  double _discount = 0;
  double _taxRate = 0.0;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    final db = context.read<AppDatabase>();
    _products = await db.listProducts(query: _searchCtrl.text.trim());
    setState(() => _loading = false);
  }

  void _addProduct(Product p) {
    final idx = _items.indexWhere((e) => e.productId == p.id);
    if (idx == -1) {
      _items.add(SaleItem(productId: p.id!, productName: p.name, unitPrice: p.price, quantity: 1));
    } else {
      final i = _items[idx];
      _items[idx] = SaleItem(productId: i.productId, productName: i.productName, unitPrice: i.unitPrice, quantity: i.quantity + 1);
    }
    setState(() {});
  }

  void _increment(int index) {
    final i = _items[index];
    _items[index] = SaleItem(productId: i.productId, productName: i.productName, unitPrice: i.unitPrice, quantity: i.quantity + 1);
    setState(() {});
  }

  void _decrement(int index) {
    final i = _items[index];
    if (i.quantity <= 1) return;
    _items[index] = SaleItem(productId: i.productId, productName: i.productName, unitPrice: i.unitPrice, quantity: i.quantity - 1);
    setState(() {});
  }

  void _remove(int index) {
    _items.removeAt(index);
    setState(() {});
  }

  Future<void> _checkout() async {
    if (_items.isEmpty) return;
    final db = context.read<AppDatabase>();
    final printer = context.read<PrinterService>();

    double total = _items.fold(0, (s, i) => s + i.subtotal);
    total = total - _discount + (total - _discount) * _taxRate;

    final ctrl = TextEditingController(text: total.toStringAsFixed(2));
    final paid = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Payment'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Paid amount'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, double.tryParse(ctrl.text) ?? 0), child: const Text('Confirm')),
        ],
      ),
    );

    if (paid == null) return;

    final sale = Sale(
      createdAt: DateTime.now(),
      items: List.of(_items),
      discount: _discount,
      taxRate: _taxRate,
      paidAmount: paid,
    );

    final saleId = await db.createSale(sale);
    final saved = await db.getSale(saleId);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sale completed')));
    setState(() {
      _items.clear();
      _discount = 0;
      _taxRate = 0;
    });

    if (saved != null) {
      await printer.printReceipt(saved);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barcode = context.read<BarcodeService>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('POS'),
        actions: [
          IconButton(
            onPressed: _checkout,
            icon: const Icon(Icons.receipt_long),
            tooltip: 'Checkout',
          ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Search product or scan barcode...',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: () async {
                          await showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              contentPadding: EdgeInsets.zero,
                              content: AspectRatio(
                                aspectRatio: 1,
                                child: StatefulBuilder(builder: (context, setS) {
                                  barcode.start();
                                  return MobileScanner(
                                    controller: barcode.controller,
                                    onDetect: (capture) async {
                                      final code = capture.barcodes.first.rawValue;
                                      if (code != null && code.isNotEmpty) {
                                        final p = await context.read<AppDatabase>().getProductByBarcode(code);
                                        if (p != null && mounted) {
                                          Navigator.pop(context);
                                          _addProduct(p);
                                        }
                                      }
                                    },
                                  );
                                }),
                              ),
                            ),
                          );
                          barcode.stop();
                        },
                      ),
                    ),
                    onChanged: (_) => _loadProducts(),
                  ),
                ),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : GridView.builder(
                          padding: const EdgeInsets.all(8),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 1.8,
                          ),
                          itemCount: _products.length,
                          itemBuilder: (context, index) {
                            final p = _products[index];
                            return ProductTile(product: p, onTap: () => _addProduct(p));
                          },
                        ),
                )
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: _discount.toStringAsFixed(2),
                          decoration: const InputDecoration(labelText: 'Discount'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (v) => setState(() => _discount = double.tryParse(v) ?? 0),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          initialValue: _taxRate.toStringAsFixed(2),
                          decoration: const InputDecoration(labelText: 'Tax Rate'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (v) => setState(() => _taxRate = double.tryParse(v) ?? 0),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: CartWidget(
                    items: _items,
                    discount: _discount,
                    taxRate: _taxRate,
                    onIncrement: _increment,
                    onDecrement: _decrement,
                    onRemove: _remove,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _items.isEmpty ? null : _checkout,
                      icon: const Icon(Icons.payment),
                      label: const Text('Pay'),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
