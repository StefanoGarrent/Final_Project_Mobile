class Product {
  final int id;
  final String title;
  final String description;
  final int price; 
  final double discountPercentage;
  final double rating;
  final int stock;
  final String brand;
  final String category;
  final String thumbnail;
  final List<String> images;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.category,
    required this.thumbnail,
    required this.images,
  });

  
  factory Product.fromJson(Map<String, dynamic> json) {
    
    
    int safeParseInt(dynamic val) {
      if (val == null) return 0;
      if (val is int) return val;
      if (val is double) return val.toInt();
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    
    double safeParseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is double) return val;
      if (val is int) return val.toDouble();
      if (val is String) return double.tryParse(val) ?? 0.0;
      return 0.0;
    }

    
    String safeParseString(dynamic val) {
      if (val == null) return '';
      return val.toString();
    }

    
    List<String> safeParseStringList(dynamic val) {
      if (val == null || val is! List) return [];
      
      return val
          .where((item) => item != null)
          .map((item) => item.toString())
          .toList();
    }

    return Product(
      id: safeParseInt(json['id']),
      title: safeParseString(json['title']),
      description: safeParseString(json['description']),
      price: safeParseInt(json['price']),
      discountPercentage: safeParseDouble(json['discountPercentage']),
      rating: safeParseDouble(json['rating']),
      stock: safeParseInt(json['stock']),
      brand: safeParseString(json['brand']),
      category: safeParseString(json['category']),
      thumbnail: safeParseString(json['thumbnail']),
      images: safeParseStringList(json['images']),
    );
  }
}