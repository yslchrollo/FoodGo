enum OrderStatus {
  pending('Pending'),
  preparing('Preparing'),
  outForDelivery('Out for Delivery'),
  delivered('Delivered');

  final String label;
  const OrderStatus(this.label);

  static OrderStatus fromString(String? value) {
    return OrderStatus.values.firstWhere(
      (s) => s.label.toLowerCase() == (value ?? '').toLowerCase(),
      orElse: () => OrderStatus.pending,
    );
  }

  int get stepIndex => OrderStatus.values.indexOf(this);

  OrderStatus? get nextStatus {
    switch (this) {
      case OrderStatus.pending:
        return OrderStatus.preparing;
      case OrderStatus.preparing:
        return OrderStatus.outForDelivery;
      case OrderStatus.outForDelivery:
        return OrderStatus.delivered;
      case OrderStatus.delivered:
        return null;
    }
  }
}

class OrderItem {
  final String productId;
  final String productName;
  final double price;
  final int quantity;
  final String imagePath;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.imagePath,
  });

  double get subtotal => price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'price': price,
      'quantity': quantity,
      'imagePath': imagePath,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
      imagePath: map['imagePath'] ?? 'assets/images/chicken_silog.png',
    );
  }
}

class FoodOrder {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String vendorId;
  final String vendorName;
  final String deliveryLocation;
  final String deliveryNotes;
  final List<OrderItem> items;
  final double totalAmount;
  final String paymentMethod;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FoodOrder({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.vendorId,
    required this.vendorName,
    required this.deliveryLocation,
    this.deliveryNotes = '',
    required this.items,
    required this.totalAmount,
    this.paymentMethod = 'Cash on Delivery / Pickup',
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  FoodOrder copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? vendorId,
    String? vendorName,
    String? deliveryLocation,
    String? deliveryNotes,
    List<OrderItem>? items,
    double? totalAmount,
    String? paymentMethod,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FoodOrder(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      vendorId: vendorId ?? this.vendorId,
      vendorName: vendorName ?? this.vendorName,
      deliveryLocation: deliveryLocation ?? this.deliveryLocation,
      deliveryNotes: deliveryNotes ?? this.deliveryNotes,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'vendorId': vendorId,
      'vendorName': vendorName,
      'deliveryLocation': deliveryLocation,
      'deliveryNotes': deliveryNotes,
      'items': items.map((e) => e.toMap()).toList(),
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'status': status.label,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory FoodOrder.fromMap(Map<String, dynamic> map, String docId) {
    return FoodOrder(
      id: docId,
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      vendorId: map['vendorId'] ?? '',
      vendorName: map['vendorName'] ?? '',
      deliveryLocation: map['deliveryLocation'] ?? '',
      deliveryNotes: map['deliveryNotes'] ?? '',
      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      paymentMethod: map['paymentMethod'] ?? 'Cash on Delivery / Pickup',
      status: OrderStatus.fromString(map['status']),
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }
}
