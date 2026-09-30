class Product {
  const Product({
    this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    this.isActive = true,
  });

  final int? id;
  final String name;
  final String description;
  final String category;
  final double price;
  final bool isActive;

  Product copyWith({
    int? id,
    String? name,
    String? description,
    String? category,
    double? price,
    bool? isActive,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory Product.fromMap(Map<String, Object?> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      price: (map['price'] as num).toDouble(),
      isActive: (map['is_active'] as int) == 1,
    );
  }
}
