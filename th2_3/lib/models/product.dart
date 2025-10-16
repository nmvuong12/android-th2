import 'dart:convert';

class Product {
  final int? id;
  final String name;
  final double price;
  final String description;
  final List<String> imagePaths;
  final String category;
  final bool hasDiscount;
  final DateTime? discountStartAt;

  const Product({
    this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imagePaths,
    required this.category,
    required this.hasDiscount,
    required this.discountStartAt,
  });

  Product copyWith({
    int? id,
    String? name,
    double? price,
    String? description,
    List<String>? imagePaths,
    String? category,
    bool? hasDiscount,
    DateTime? discountStartAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      imagePaths: imagePaths ?? this.imagePaths,
      category: category ?? this.category,
      hasDiscount: hasDiscount ?? this.hasDiscount,
      discountStartAt: discountStartAt ?? this.discountStartAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'image_paths': jsonEncode(imagePaths),
      'category': category,
      'has_discount': hasDiscount ? 1 : 0,
      'discount_start_at': discountStartAt?.millisecondsSinceEpoch,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    final dynamic imagesRaw = map['image_paths'];
    final List<String> images = imagesRaw == null
        ? <String>[]
        : List<String>.from(jsonDecode(imagesRaw as String));

    return Product(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      price: (map['price'] is int)
          ? (map['price'] as int).toDouble()
          : (map['price'] as num?)?.toDouble() ?? 0.0,
      description: map['description'] as String? ?? '',
      imagePaths: images,
      category: map['category'] as String? ?? '',
      hasDiscount: (map['has_discount'] as int? ?? 0) == 1,
      discountStartAt: (map['discount_start_at'] == null)
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              map['discount_start_at'] as int,
            ),
    );
  }
}


