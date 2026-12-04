class FoodProduct {
  final String id;
  final String vendorId;
  final String vendorName;
  final String name;
  final String description;
  final double price;
  final String category;
  final String imagePath;
  final bool isAvailable;
  final DateTime createdAt;

  const FoodProduct({
    required this.id,
    required this.vendorId,
    required this.vendorName,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imagePath,
    this.isAvailable = true,
    required this.createdAt,
  });

  FoodProduct copyWith({
    String? id,
    String? vendorId,
    String? vendorName,
    String? name,
    String? description,
    double? price,
    String? category,
    String? imagePath,
    bool? isAvailable,
    DateTime? createdAt,
  }) {
    return FoodProduct(
      id: id ?? this.id,
      vendorId: vendorId ?? this.vendorId,
      vendorName: vendorName ?? this.vendorName,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vendorId': vendorId,
      'vendorName': vendorName,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'imagePath': imagePath,
      'isAvailable': isAvailable,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FoodProduct.fromMap(Map<String, dynamic> map, String docId) {
    return FoodProduct(
      id: docId,
      vendorId: map['vendorId'] ?? '',
      vendorName: map['vendorName'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      category: map['category'] ?? 'Rice Meals',
      imagePath: map['imagePath'] ?? 'assets/images/chicken_silog.png',
      isAvailable: map['isAvailable'] ?? true,
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
