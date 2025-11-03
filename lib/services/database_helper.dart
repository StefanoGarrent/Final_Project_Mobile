import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/app_user.dart';
import '../models/models.dart'; 

class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    String path = join(await getDatabasesPath(), 'katalog.db');
    return await openDatabase(
      path,
      version: 3, 
      onCreate: _onCreate,
      onUpgrade: _onUpgrade, 
    );
  }

  Future _onCreate(Database db, int version) async {
    
    await _createTables(db);
  }

  
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    
    if (oldVersion < 2) {
      await _createCartAndOrderTables(db); 
    }
    
    
    if (oldVersion < 3) {
      
      await db.execute('''
        ALTER TABLE cart_items ADD COLUMN product_stock INTEGER NOT NULL DEFAULT 0
      ''');
    }
  }
  

  
  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        username TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        nomor_hp TEXT,
        kesan_pesan TEXT,
        avatar_url TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        product_id INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
    
    await _createCartAndOrderTables(db);
  }

  
  Future<void> _createCartAndOrderTables(Database db) async {
    
    await db.execute('''
      CREATE TABLE cart_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        product_id INTEGER NOT NULL,
        product_title TEXT NOT NULL,
        product_image TEXT NOT NULL,
        product_stock INTEGER NOT NULL,
        price INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        UNIQUE(user_id, product_id) ON CONFLICT REPLACE,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        store_name TEXT NOT NULL,
        store_address TEXT NOT NULL,
        store_lat REAL NOT NULL,
        store_lon REAL NOT NULL,
        total_price INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_title TEXT NOT NULL,
        product_image TEXT NOT NULL,
        price INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');
  }
  
  
  
  
  Future<void> registerUser(AppUser user, String passwordHash) async {
    final db = await database;
    await db.insert('users', user.toMapForDb(passwordHash), conflictAlgorithm: ConflictAlgorithm.fail);
  }
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (maps.isNotEmpty) return maps.first;
    return null;
  }
  Future<void> updateUser(AppUser user) async {
    final db = await database;
    await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }
  Future<void> updatePasswordHash(String userId, String newHash) async {
    final db = await database;
    await db.update('users', {'password_hash': newHash}, where: 'id = ?', whereArgs: [userId]);
  }

  
  Future<void> addFavorite(String userId, int productId) async {
    final db = await database;
    await db.insert('favorites', {'user_id': userId, 'product_id': productId}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }
  Future<void> removeFavorite(String userId, int productId) async {
    final db = await database;
    await db.delete('favorites', where: 'user_id = ? AND product_id = ?', whereArgs: [userId, productId]);
  }
  Future<List<int>> getFavoriteIds(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('favorites', columns: ['product_id'], where: 'user_id = ?', whereArgs: [userId]);
    return List.generate(maps.length, (i) => maps[i]['product_id']);
  }

  
  Future<List<CartItem>> getCart(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('cart_items', where: 'user_id = ?', whereArgs: [userId]);
    return List.generate(maps.length, (i) => CartItem.fromMap(maps[i]));
  }
  Future<void> addToCart(CartItem item) async {
    final db = await database;
    await db.insert(
      'cart_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  Future<void> updateCartQuantity(int cartItemId, int quantity) async {
    final db = await database;
    await db.update('cart_items', {'quantity': quantity}, where: 'id = ?', whereArgs: [cartItemId]);
  }
  Future<void> removeCartItem(int cartItemId) async {
    final db = await database;
    await db.delete('cart_items', where: 'id = ?', whereArgs: [cartItemId]);
  }
  Future<void> clearCartItems(String userId, List<int> cartItemIds) async {
    final db = await database;
    await db.delete(
      'cart_items',
      where: 'user_id = ? AND id IN (${cartItemIds.map((_) => '?').join(',')})',
      whereArgs: [userId, ...cartItemIds],
    );
  }

  
  Future<int> createOrder(Order order, List<CartItem> items) async {
    final db = await database;
    return await db.transaction((txn) async {
      int orderId = await txn.insert('orders', order.toMap());
      Batch batch = txn.batch();
      for (var item in items) {
        batch.insert('order_items', {
          'order_id': orderId,
          'product_id': item.productId,
          'product_title': item.productTitle,
          'product_image': item.productImage,
          'price': item.price,
          'quantity': item.quantity,
        });
      }
      await batch.commit();
      return orderId;
    });
  }
  Future<List<Order>> getOrders(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('orders', where: 'user_id = ?', orderBy: 'created_at DESC', whereArgs: [userId]);
    return List.generate(maps.length, (i) => Order.fromMap(maps[i]));
  }
  Future<List<OrderItem>> getOrderItems(int orderId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('order_items', where: 'order_id = ?', whereArgs: [orderId]);
    return List.generate(maps.length, (i) => OrderItem.fromMap(maps[i]));
  }
  Future<void> deleteOrder(int orderId) async {
    final db = await database;
    await db.delete('orders', where: 'id = ?', whereArgs: [orderId]);
  }
}