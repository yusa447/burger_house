import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/cart_item.dart';
import '../models/order_summary.dart';
import '../models/product.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'burger_house.db';
  static const int _databaseVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final databasesPath = await getDatabasesPath();
    final databasePath = path.join(databasesPath, _databaseName);

    _database = await openDatabase(
      databasePath,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDatabase,
    );

    return _database!;
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        price REAL NOT NULL CHECK(price >= 0),
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_name TEXT NOT NULL,
        phone TEXT NOT NULL,
        address TEXT NOT NULL,
        delivery_type TEXT NOT NULL,
        payment_method TEXT NOT NULL,
        total REAL NOT NULL CHECK(total >= 0),
        status TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER,
        product_name TEXT NOT NULL,
        unit_price REAL NOT NULL,
        quantity INTEGER NOT NULL CHECK(quantity > 0),
        subtotal REAL NOT NULL,
        FOREIGN KEY(order_id) REFERENCES orders(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE admins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    await _seedProducts(db);
    await db.insert('admins', {'username': 'admin', 'password': '1234'});
  }

  Future<void> _seedProducts(Database db) async {
    const products = [
      Product(
        name: 'Klasik Burger',
        description: 'Dana köfte, marul, domates, turşu ve Burger House sosu.',
        category: 'burger',
        price: 185,
      ),
      Product(
        name: 'Cheeseburger',
        description: 'Dana köfte, çift cheddar, karamelize soğan ve özel sos.',
        category: 'burger',
        price: 215,
      ),
      Product(
        name: 'Acılı BBQ Burger',
        description: 'Dana köfte, jalapeno, çıtır soğan ve tütsülenmiş BBQ sos.',
        category: 'burger',
        price: 235,
      ),
      Product(
        name: 'Double House Burger',
        description: 'İki kat dana köfte, çift cheddar, turşu ve house sos.',
        category: 'burger',
        price: 285,
      ),
      Product(
        name: 'Klasik Patates',
        description: 'Altın sarısı, çıtır ve baharatlı patates kızartması.',
        category: 'patates',
        price: 70,
      ),
      Product(
        name: 'Cheddarlı Patates',
        description: 'Eritilmiş cheddar ve çıtır soğan ile servis edilir.',
        category: 'patates',
        price: 95,
      ),
      Product(
        name: 'Soğan Halkası',
        description: 'Dışı çıtır, içi yumuşak 8 adet soğan halkası.',
        category: 'patates',
        price: 85,
      ),
      Product(
        name: 'Kutu Kola',
        description: '330 ml buz gibi gazlı içecek.',
        category: 'icecek',
        price: 45,
      ),
      Product(
        name: 'Ev Yapımı Ayran',
        description: 'Bol köpüklü, ferahlatıcı 300 ml yayık ayranı.',
        category: 'icecek',
        price: 38,
      ),
      Product(
        name: 'Limonata',
        description: 'Taze limonlarla günlük hazırlanan 300 ml limonata.',
        category: 'icecek',
        price: 55,
      ),
      Product(
        name: 'BBQ Sos',
        description: 'Tütsülenmiş aromalı özel BBQ sos.',
        category: 'sos',
        price: 18,
      ),
      Product(
        name: 'Trüflü Mayonez',
        description: 'Trüf aromalı el yapımı özel mayonez.',
        category: 'sos',
        price: 22,
      ),
      Product(
        name: 'Ballı Hardal',
        description: 'Bal ve hardalın dengeli birleşimi.',
        category: 'sos',
        price: 18,
      ),
    ];

    final batch = db.batch();
    for (final product in products) {
      batch.insert('products', product.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<List<Product>> getProducts({bool includeInactive = false}) async {
    final db = await database;
    final maps = await db.query(
      'products',
      where: includeInactive ? null : 'is_active = ?',
      whereArgs: includeInactive ? null : [1],
      orderBy: 'category ASC, name COLLATE NOCASE ASC',
    );
    return maps.map(Product.fromMap).toList();
  }

  Future<int> insertProduct(Product product) async {
    final db = await database;
    return db.insert('products', product.toMap());
  }

  Future<int> updateProduct(Product product) async {
    if (product.id == null) {
      throw ArgumentError('Güncellenecek ürünün id değeri bulunmalıdır.');
    }
    final db = await database;
    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> setProductActive(int productId, bool isActive) async {
    final db = await database;
    return db.update(
      'products',
      {'is_active': isActive ? 1 : 0},
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  Future<bool> authenticateAdmin(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'admins',
      columns: ['id'],
      where: 'username = ? AND password = ?',
      whereArgs: [username.trim(), password],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<int> createOrder({
    required String customerName,
    required String phone,
    required String address,
    required String deliveryType,
    required String paymentMethod,
    required List<CartItem> items,
  }) async {
    if (items.isEmpty) {
      throw StateError('Boş sepet ile sipariş oluşturulamaz.');
    }

    final db = await database;
    return db.transaction((transaction) async {
      final total = items.fold<double>(0, (sum, item) => sum + item.subtotal);
      final orderId = await transaction.insert('orders', {
        'customer_name': customerName.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'delivery_type': deliveryType,
        'payment_method': paymentMethod,
        'total': total,
        'status': 'Alındı',
        'created_at': DateTime.now().toIso8601String(),
      });

      final batch = transaction.batch();
      for (final item in items) {
        batch.insert('order_items', {
          'order_id': orderId,
          'product_id': item.product.id,
          'product_name': item.product.name,
          'unit_price': item.product.price,
          'quantity': item.quantity,
          'subtotal': item.subtotal,
        });
      }
      await batch.commit(noResult: true);
      return orderId;
    });
  }

  Future<List<OrderSummary>> getOrders() async {
    final db = await database;
    final maps = await db.query('orders', orderBy: 'id DESC');
    return maps.map(OrderSummary.fromMap).toList();
  }

  Future<List<OrderLine>> getOrderLines(int orderId) async {
    final db = await database;
    final maps = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'id ASC',
    );
    return maps.map(OrderLine.fromMap).toList();
  }

  Future<int> updateOrderStatus(int orderId, String status) async {
    final db = await database;
    return db.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  Future<Map<String, num>> getDashboardStats() async {
    final db = await database;
    final productCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM products WHERE is_active = 1'),
        ) ??
        0;
    final orderCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM orders'),
        ) ??
        0;
    final activeOrderCount = Sqflite.firstIntValue(
          await db.rawQuery(
            "SELECT COUNT(*) FROM orders WHERE status NOT IN ('Teslim Edildi', 'İptal Edildi')",
          ),
        ) ??
        0;
    final revenueResult = await db.rawQuery(
      "SELECT COALESCE(SUM(total), 0) AS total FROM orders WHERE status != 'İptal Edildi'",
    );
    final revenue = (revenueResult.first['total'] as num?) ?? 0;

    return {
      'productCount': productCount,
      'orderCount': orderCount,
      'activeOrderCount': activeOrderCount,
      'revenue': revenue,
    };
  }
}
