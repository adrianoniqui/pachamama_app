import 'package:equatable/equatable.dart';

class OrderItem extends Equatable {
  final String productId;
  final String name;
  final int quantity;
  final double price;
  final String notes;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.price,
    this.notes = '',
  });

  double get total => quantity * price;

  @override
  List<Object?> get props => [productId, name, quantity, price, notes];
}

class OrderEntity extends Equatable {
  final String id;
  final String tableNumber;
  final String status; // 'pending', 'ready', 'served', 'paid', 'cancelled'
  final List<OrderItem> items;
  final double subtotal;
  final double total;
  final String paymentMethod;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderEntity({
    required this.id,
    required this.tableNumber,
    required this.status,
    required this.items,
    required this.subtotal,
    required this.total,
    required this.paymentMethod,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    tableNumber,
    status,
    items,
    subtotal,
    total,
    paymentMethod,
    createdBy,
    createdAt,
    updatedAt,
  ];
}
