import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItemModel {
  final String productId;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;
  final String size;
  final String color;

  const OrderItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.size,
    required this.color,
  });

  double get total => price * quantity;

  factory OrderItemModel.fromMap(Map<String, dynamic> map) => OrderItemModel(
        productId: map['productId'] as String? ?? '',
        name: map['name'] as String? ?? '',
        imageUrl: map['imageUrl'] as String? ?? '',
        price: (map['price'] as num?)?.toDouble() ?? 0.0,
        quantity: (map['quantity'] as num?)?.toInt() ?? 1,
        size: map['size'] as String? ?? 'M',
        color: map['color'] as String? ?? 'Default',
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'imageUrl': imageUrl,
        'price': price,
        'quantity': quantity,
        'size': size,
        'color': color,
      };
}

class OrderModel {
  final String id;
  final String userId;
  final List<OrderItemModel> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String status;
  final String paymentMethod;
  final Map<String, dynamic> shippingAddress;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.status,
    required this.paymentMethod,
    required this.shippingAddress,
    this.createdAt,
    this.updatedAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    final rawItems = map['items'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((item) =>
                OrderItemModel.fromMap(Map<String, dynamic>.from(item)))
            .toList()
        : <OrderItemModel>[];

    return OrderModel(
      id: map['id'] as String? ?? map['orderId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      items: items,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      total: (map['total'] as num?)?.toDouble() ??
          (map['totalAmount'] as num?)?.toDouble() ??
          0.0,
      status: map['status'] as String? ?? 'Pending',
      paymentMethod: map['paymentMethod'] as String? ?? 'Cash on Delivery',
      shippingAddress: Map<String, dynamic>.from(
        map['shippingAddress'] as Map? ??
            map['deliveryAddress'] as Map? ??
            map['address'] as Map? ??
            {},
      ),
      createdAt: map['createdAt'] as Timestamp?,
      updatedAt: map['updatedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap({Object? createdAtValue, Object? updatedAtValue}) {
    return {
      'id': id,
      'orderId': id,
      'userId': userId,
      'userName': shippingAddress['fullName'] ?? '',
      'userEmail': shippingAddress['email'] ?? '',
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'total': total,
      'totalAmount': total,
      'status': status,
      'paymentMethod': paymentMethod,
      'shippingAddress': shippingAddress,
      'deliveryAddress': shippingAddress,
      'address': shippingAddress,
      'createdAt': createdAtValue ?? createdAt,
      'updatedAt': updatedAtValue ?? updatedAt,
    };
  }
}
