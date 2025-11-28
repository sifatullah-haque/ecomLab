import 'product.dart';

class Order {
  final String id;
  final String userId;
  final List<Product> products;
  final double totalAmount;
  final DateTime orderDate;
  final String status;

  Order({
    required this.id,
    required this.userId,
    required this.products,
    required this.totalAmount,
    required this.orderDate,
    this.status = 'Pending',
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      userId: json['userId'] as String? ?? '',
      products: (json['products'] as List)
          .map((p) => Product.fromJson(p as Map<String, dynamic>))
          .toList(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      orderDate: json['orderDate'] is String
          ? DateTime.parse(json['orderDate'] as String)
          : (json['orderDate'] as dynamic).toDate(),
      status: (json['status'] as String?) ?? 'Pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'products': products.map((p) => p.toJson()).toList(),
      'totalAmount': totalAmount,
      'orderDate': orderDate.toIso8601String(),
      'status': status,
    };
  }
}

