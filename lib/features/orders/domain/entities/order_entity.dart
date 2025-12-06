import 'package:equatable/equatable.dart';
import 'order_item.dart';

/// Orden completa del restaurante con items, mesa, estado y pagos.
class OrderEntity extends Equatable {
  final String id;
  final String tableNumber;
  final String status;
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
