import 'package:flutter/material.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import 'database_helper.dart';
import '../models/app_user.dart';
import '../models/product.dart';
import '../models/models.dart'; 
import 'notification_service.dart';

class AuthProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  
  AppUser? _user;
  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;

  List<int> _favoriteProductIds = [];
  bool isFavorite(int productId) {
    return _favoriteProductIds.contains(productId);
  }

  
  List<CartItem> _cartItems = [];
  List<CartItem> get cartItems => _cartItems;

  List<Order> _orders = [];
  List<Order> get orders => _orders;
  

  
  Future<String> register({
    required String email,
    required String username,
    required String password,
  }) async {
    try {
      final String hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt());
      final String userId = const Uuid().v4();
      final newUser = AppUser(
        id: userId,
        username: username,
        email: email.toLowerCase(),
      );
      await _db.registerUser(newUser, hashedPassword);
      return 'sukses';
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        return 'Email ini sudah terdaftar. Silakan gunakan email lain.';
      }
      return 'Error database: $e';
    } catch (e) {
      return e.toString();
    }
  }
  
  Future<String> login({
    required String email,
    required String password,
  }) async {
    try {
      final userDataMap = await _db.getUserByEmail(email.toLowerCase());
      if (userDataMap == null) {
        return 'Email atau password salah.';
      }

      final String passwordHash = userDataMap['password_hash'];
      final bool isPasswordCorrect = BCrypt.checkpw(password, passwordHash);
      if (!isPasswordCorrect) {
        return 'Email atau password salah.';
      }

      _user = AppUser.fromMap(userDataMap);
      
      
      await _loadFavorites();
      await loadCart(); 
      await loadOrders(); 
      

      notifyListeners();
      return 'sukses';

    } catch (e) {
      return e.toString();
    }
  }

  void logout() {
    _user = null;
    _favoriteProductIds = [];
    _cartItems = []; 
    _orders = []; 
    notifyListeners();
  }

  Future<void> loadUserSession() async {
    
    return;
  }
  
  
  Future<String> updateProfile(AppUser updatedUser) async {
    try {
      await _db.updateUser(updatedUser);
      _user = updatedUser;
      notifyListeners();
      return 'sukses';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String> updatePassword(String newPassword) async {
    if (_user == null) return "Anda harus login dulu.";
    try {
      final String newHashedPassword = BCrypt.hashpw(newPassword, BCrypt.gensalt());
      await _db.updatePasswordHash(_user!.id, newHashedPassword);
      return 'sukses';
    } catch (e) {
      return e.toString();
    }
  }

  
  Future<void> _loadFavorites() async {
    if (_user == null) return;
    _favoriteProductIds = await _db.getFavoriteIds(_user!.id);
  }

  Future<void> toggleFavorite(int productId) async {
    if (_user == null) return;
    final userId = _user!.id;
    
    if (isFavorite(productId)) {
      _favoriteProductIds.remove(productId);
      await _db.removeFavorite(userId, productId);
    } else {
      _favoriteProductIds.add(productId);
      await _db.addFavorite(userId, productId);
      
      NotificationService().showNotification(
        "Favorit Ditambahkan",
        "Produk telah berhasil ditambahkan ke daftar favorit Anda."
      );
    }
    notifyListeners();
  }

  
  Future<void> loadCart() async {
    if (_user == null) return;
    _cartItems = await _db.getCart(_user!.id);
    notifyListeners();
  }

  Future<String> addToCart(Product product, int quantity) async {
    if (_user == null) return "Gagal: Anda harus login";

    try {
      final existingItemIndex = _cartItems.indexWhere((item) => item.productId == product.id);

      int newQuantity = quantity;
      if (existingItemIndex != -1) {
        
        newQuantity = _cartItems[existingItemIndex].quantity + quantity;
      }
      
      
      if (newQuantity > product.stock) {
        newQuantity = product.stock;
        if(newQuantity <= 0) return "Stok produk habis.";
      }

      final item = CartItem(
        
        userId: _user!.id,
        productId: product.id,
        productTitle: product.title,
        productImage: product.thumbnail,
        productStock: product.stock, 
        price: product.price,
        quantity: newQuantity,
      );
      
      await _db.addToCart(item);
      await loadCart(); 
      return "sukses";
    } catch (e) {
      return "Gagal menambah keranjang: $e";
    }
  }

  Future<void> updateCartQuantity(int cartItemId, int newQuantity, int stock) async {
    if (newQuantity > stock) {
      newQuantity = stock;
    }
    
    if (newQuantity <= 0) {
      await removeCartItem(cartItemId);
    } else {
      await _db.updateCartQuantity(cartItemId, newQuantity);
      await loadCart(); 
    }
  }

  Future<void> removeCartItem(int cartItemId) async {
    await _db.removeCartItem(cartItemId);
    await loadCart(); 
  }
  

  
  Future<void> loadOrders() async {
    if (_user == null) return;
    _orders = await _db.getOrders(_user!.id);
    notifyListeners();
  }

  Future<List<OrderItem>> getOrderItems(int orderId) async {
    return await _db.getOrderItems(orderId);
  }

  Future<String> checkout(List<CartItem> itemsToCheckout, StoreLocation store) async {
    if (_user == null) return "User tidak ditemukan.";

    try {
      
      int totalPrice = itemsToCheckout.fold(0, (sum, item) => sum + (item.price * item.quantity));

      final newOrder = Order(
        userId: _user!.id,
        storeName: store.name,
        storeAddress: store.address,
        storeLat: store.latitude,
        storeLon: store.longitude,
        totalPrice: totalPrice,
        createdAt: DateTime.now().toIso8601String(),
      );

      
      await _db.createOrder(newOrder, itemsToCheckout);

      
      final itemIds = itemsToCheckout.map((item) => item.id!).toList();
      await _db.clearCartItems(_user!.id, itemIds);

      
      await loadCart();
      await loadOrders();
      
      
      NotificationService().showNotification(
        "Checkout Berhasil",
        "Pesanan Anda telah dibuat dan menunggu pengambilan."
      );
      
      return "sukses";

    } catch (e) {
      return "Gagal checkout: ${e.toString()}";
    }
  }

  Future<void> deleteOrder(int orderId) async {
    await _db.deleteOrder(orderId);
    await loadOrders(); 
  }
  
}