class Vendor {
  final String id;
  final String name;
  final String description;
  final String stallLocation;
  final String imagePath;
  final List<String> categories;
  final bool isOpen;
  final bool isActive;
  final double rating;
  final int prepTimeMinutes;
  final String ownerUserId;
  final String contactEmail;

  const Vendor({
    required this.id,
    required this.name,
    required this.description,
    required this.stallLocation,
    required this.imagePath,
    required this.categories,
    this.isOpen = true,
    this.isActive = true,
    this.rating = 4.8,
    this.prepTimeMinutes = 15,
    this.ownerUserId = '',
    this.contactEmail = '',
  });

  Vendor copyWith({
    String? id,
    String? name,
    String? description,
    String? stallLocation,
    String? imagePath,
    List<String>? categories,
    bool? isOpen,
    bool? isActive,
    double? rating,
    int? prepTimeMinutes,
    String? ownerUserId,
    String? contactEmail,
  }) {
    return Vendor(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      stallLocation: stallLocation ?? this.stallLocation,
      imagePath: imagePath ?? this.imagePath,
      categories: categories ?? this.categories,
      isOpen: isOpen ?? this.isOpen,
      isActive: isActive ?? this.isActive,
      rating: rating ?? this.rating,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      contactEmail: contactEmail ?? this.contactEmail,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'stallLocation': stallLocation,
      'imagePath': imagePath,
      'categories': categories,
      'isOpen': isOpen,
      'isActive': isActive,
      'rating': rating,
      'prepTimeMinutes': prepTimeMinutes,
      'ownerUserId': ownerUserId,
      'contactEmail': contactEmail,
    };
  }

  factory Vendor.fromMap(Map<String, dynamic> map, String docId) {
    return Vendor(
      id: docId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      stallLocation: map['stallLocation'] ?? '',
      imagePath: map['imagePath'] ?? 'assets/images/chicken_silog.jpg',
      categories: List<String>.from(map['categories'] ?? []),
      isOpen: map['isOpen'] ?? true,
      isActive: map['isActive'] ?? true,
      rating: (map['rating'] ?? 4.8).toDouble(),
      prepTimeMinutes: map['prepTimeMinutes'] ?? 15,
      ownerUserId: map['ownerUserId'] ?? '',
      contactEmail: map['contactEmail'] ?? '',
    );
  }
}
