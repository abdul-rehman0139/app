import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user.dart';
import '../models/product.dart';
import '../models/customer.dart';
import '../models/sale.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._();
  AppDatabase._();

  Database? _db;

  Database get db => _db!;

  Future<void> init() async {
    if (_db != null) return;
    final docs = await getApplicationDocumentsDirectory();
    final String dbPath = p.join(docs.path, 'pos_mart.db');
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: _onCreate,
      onConfigure: (d) async {
        await d.execute('PRAGMA foreign_keys = ON');
      },
    );
    await _ensureDefaultAdmin();
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        created_at TEXT NOT NULL
      );
    ''');

    // Products
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sku TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        stock INTEGER NOT NULL,
        barcode TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT
      );
    ''');

    // Customers
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        created_at TEXT NOT NULL
      );
    ''');

    // Sales
    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER,
        created_at TEXT NOT NULL,
        discount REAL NOT NULL DEFAULT 0,
        tax_rate REAL NOT NULL DEFAULT 0,
        paid_amount REAL NOT NULL DEFAULT 0,
        FOREIGN KEY(customer_id) REFERENCES customers(id) ON DELETE SET NULL
      );
    ''');

    // Sale Items
    await db.execute('''
      CREATE TABLE sale_items (
        sale_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        unit_price REAL NOT NULL,
        quantity INTEGER NOT NULL,
        PRIMARY KEY (sale_id, product_id),
        FOREIGN KEY(sale_id) REFERENCES sales(id) ON DELETE CASCADE,
        FOREIGN KEY(product_id) REFERENCES products(id)
      );
    ''');

    // Indexes
    await db.execute('CREATE INDEX idx_products_name ON products(name);');
    await db.execute('CREATE INDEX idx_products_barcode ON products(barcode);');
    await db.execute('CREATE INDEX idx_customers_name ON customers(name);');
    await db.execute('CREATE INDEX idx_sales_created_at ON sales(created_at);');
  }

  Future<void> _ensureDefaultAdmin() async {
    final users = await db.query('users', limit: 1);
    if (users.isEmpty) {
      final now = DateTime.now();
      final String hash = AppUser.hashPassword(username: 'admin', password: 'admin');
      await db.insert('users', {
        'username': 'admin',
        'password_hash': hash,
        'created_at': now.toIso8601String(),
      });
    }
  }

  // User ops
  Future<AppUser?> getUserByUsername(String username) async {
    final rows = await db.query('users', where: 'username = ?', whereArgs: [username], limit: 1);
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  // Product ops
  Future<int> upsertProduct(Product product) async {
    if (product.id == null) {
      return db.insert('products', product.toMap());
    }
    return db.update('products', product.toMap(), where: 'id = ?', whereArgs: [product.id]);
  }

  Future<List<Product>> listProducts({String? query}) async {
    final where = (query == null || query.isEmpty) ? null : 'name LIKE ? OR sku LIKE ? OR barcode LIKE ?';
    final args = (query == null || query.isEmpty) ? null : ['%$query%', '%$query%', '%$query%'];
    final rows = await db.query('products', where: where, whereArgs: args, orderBy: 'name ASC');
    return rows.map(Product.fromMap).toList();
  }

  Future<Product?> getProductById(int id) async {
    final rows = await db.query('products', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  Future<Product?> getProductByBarcode(String code) async {
    final rows = await db.query('products', where: 'barcode = ?', whereArgs: [code], limit: 1);
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  Future<void> deleteProduct(int id) async {
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // Customer ops
  Future<int> upsertCustomer(Customer customer) async {
    if (customer.id == null) {
      return db.insert('customers', customer.toMap());
    }
    return db.update('customers', customer.toMap(), where: 'id = ?', whereArgs: [customer.id]);
  }

  Future<List<Customer>> listCustomers({String? query}) async {
    final where = (query == null || query.isEmpty) ? null : 'name LIKE ? OR phone LIKE ? OR email LIKE ?';
    final args = (query == null || query.isEmpty) ? null : ['%$query%', '%$query%', '%$query%'];
    final rows = await db.query('customers', where: where, whereArgs: args, orderBy: 'name ASC');
    return rows.map(Customer.fromMap).toList();
  }

  // Sales ops
  Future<int> createSale(Sale sale) async {
    return await db.transaction<int>((txn) async {
      final saleId = await txn.insert('sales', sale.toMap());
      for (final item in sale.items) {
        await txn.insert('sale_items', {
          'sale_id': saleId,
          ...item.toMap(),
        });
        // reduce stock
        await txn.rawUpdate(
          'UPDATE products SET stock = stock - ? WHERE id = ?',
          [item.quantity, item.productId],
        );
      }
      return saleId;
    });
  }

  Future<Sale?> getSale(int id) async {
    final rows = await db.query('sales', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    final itemsRows = await db.query('sale_items', where: 'sale_id = ?', whereArgs: [id]);
    final items = itemsRows.map(SaleItem.fromMap).toList();
    return Sale.fromMap(rows.first, items);
  }

  Future<List<Sale>> listSales({DateTime? from, DateTime? to}) async {
    String? where;
    List<Object?>? args;
    if (from != null && to != null) {
      where = 'created_at BETWEEN ? AND ?';
      args = [from.toIso8601String(), to.toIso8601String()];
    }
    final rows = await db.query('sales', where: where, whereArgs: args, orderBy: 'created_at DESC');
    final List<Sale> result = [];
    for (final s in rows) {
      final id = s['id'] as int;
      final itemsRows = await db.query('sale_items', where: 'sale_id = ?', whereArgs: [id]);
      result.add(Sale.fromMap(s, itemsRows.map(SaleItem.fromMap).toList()));
    }
    return result;
  }
}
