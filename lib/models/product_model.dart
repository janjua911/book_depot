class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final String category;
  final String brand;
  final String? author;
  final String? publisher;
  final String? isbn;
  final String? edition;
  final int? pages;
  final List<String> images;
  final String? thumbnail;
  final int stockQuantity;
  final List<String> specifications;
  final bool isFeatured;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.category,
    required this.brand,
    this.author,
    this.publisher,
    this.isbn,
    this.edition,
    this.pages,
    required this.images,
    this.thumbnail,
    required this.stockQuantity,
    this.specifications = const [],
    this.isFeatured = false,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      discountPrice: json['discount_price']?.toDouble(),
      category: json['category'] ?? '',
      brand: json['brand'] ?? '',
      author: json['author'],
      publisher: json['publisher'],
      isbn: json['isbn'],
      edition: json['edition'],
      pages: json['pages']?.toInt(),
      images: (json['images'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      thumbnail: json['thumbnail'],
      stockQuantity: json['stock_quantity'] ?? 0,
      specifications: (json['specifications'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isFeatured: json['is_featured'] ?? false,
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'discount_price': discountPrice,
      'category': category,
      'brand': brand,
      'author': author,
      'publisher': publisher,
      'isbn': isbn,
      'edition': edition,
      'pages': pages,
      'images': images,
      'thumbnail': thumbnail,
      'stock_quantity': stockQuantity,
      'specifications': specifications,
      'is_featured': isFeatured,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  double get finalPrice => discountPrice ?? price;
  
  double get discountPercent {
    if (discountPrice == null || discountPrice! >= price) return 0;
    return ((price - discountPrice!) / price * 100).roundToDouble();
  }

  bool get hasDiscount => discountPrice != null && discountPrice! < price;
  
  bool get isInStock => stockQuantity > 0;

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    double? discountPrice,
    String? category,
    String? brand,
    String? author,
    String? publisher,
    String? isbn,
    String? edition,
    int? pages,
    List<String>? images,
    String? thumbnail,
    int? stockQuantity,
    List<String>? specifications,
    bool? isFeatured,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      author: author ?? this.author,
      publisher: publisher ?? this.publisher,
      isbn: isbn ?? this.isbn,
      edition: edition ?? this.edition,
      pages: pages ?? this.pages,
      images: images ?? this.images,
      thumbnail: thumbnail ?? this.thumbnail,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      specifications: specifications ?? this.specifications,
      isFeatured: isFeatured ?? this.isFeatured,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}