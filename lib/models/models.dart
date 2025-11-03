class StoreLocation {
  final String name;
  final String address;
  final String timezoneId;
  final String assetPath;
  final double latitude;
  final double longitude;
  final Map<int, List<int>> storeHours;

  StoreLocation({
    required this.name,
    required this.address,
    required this.timezoneId,
    required this.assetPath,
    required this.latitude,
    required this.longitude,
    required this.storeHours,
  });
}

class CartItem {
  final int? id;
  final String userId;
  final int productId;
  final String productTitle;
  final String productImage;
  final int productStock;
  final int price;
  int quantity;

  CartItem({
    this.id,
    required this.userId,
    required this.productId,
    required this.productTitle,
    required this.productImage,
    required this.productStock,
    required this.price,
    required this.quantity,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'product_id': productId,
      'product_title': productTitle,
      'product_image': productImage,
      'product_stock': productStock,
      'price': price,
      'quantity': quantity,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['id'],
      userId: map['user_id'],
      productId: map['product_id'],
      productTitle: map['product_title'],
      productImage: map['product_image'],
      productStock: map['product_stock'],
      price: map['price'],
      quantity: map['quantity'],
    );
  }
}

class Order {
  final int? id;
  final String userId;
  final String storeName;
  final String storeAddress;
  final double storeLat;
  final double storeLon;
  final int totalPrice;
  final String createdAt;

  Order({
    this.id,
    required this.userId,
    required this.storeName,
    required this.storeAddress,
    required this.storeLat,
    required this.storeLon,
    required this.totalPrice,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'store_name': storeName,
      'store_address': storeAddress,
      'store_lat': storeLat,
      'store_lon': storeLon,
      'total_price': totalPrice,
      'created_at': createdAt,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'],
      userId: map['user_id'],
      storeName: map['store_name'],
      storeAddress: map['store_address'],
      storeLat: map['store_lat'],
      storeLon: map['store_lon'],
      totalPrice: map['total_price'],
      createdAt: map['created_at'],
    );
  }
}

class OrderItem {
  final int? id;
  final int orderId;
  final int productId;
  final String productTitle;
  final String productImage;
  final int price;
  final int quantity;

  OrderItem({
    this.id,
    required this.orderId,
    required this.productId,
    required this.productTitle,
    required this.productImage,
    required this.price,
    required this.quantity,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'],
      orderId: map['order_id'],
      productId: map['product_id'],
      productTitle: map['product_title'],
      productImage: map['product_image'],
      price: map['price'],
      quantity: map['quantity'],
    );
  }
}
