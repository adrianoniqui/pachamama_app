import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/order_entity.dart';
import 'order_item_model.dart';

/// Modelo de datos para órdenes completas
///
/// Esta clase extiende [OrderEntity] (entidad del dominio) y agrega
/// la capacidad de serialización/deserialización para Firebase.
///
/// **Separación de responsabilidades:**
/// - [OrderItemModel] maneja items individuales
/// - [OrderModel] maneja la orden completa con todos sus atributos
class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.tableNumber,
    required super.status,
    required super.items,
    required super.subtotal,
    required super.total,
    required super.paymentMethod,
    required super.createdBy,
    required super.createdAt,
    required super.updatedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json, String id) {
    return OrderModel(
      id: id,
      tableNumber: json['tableNumber'] ?? '',
      status: json['status'] ?? 'pending',
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => OrderItemModel.fromJson(e))
              .toList() ??
          [],
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? '',
      createdBy: json['createdBy'] ?? '',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    );
  }

  factory OrderModel.fromSnapshot(DocumentSnapshot doc) {
    return OrderModel.fromJson(doc.data() as Map<String, dynamic>, doc.id);
  }

  Map<String, dynamic> toJson() {
    return {
      'tableNumber': tableNumber,
      'status': status,
      'items': items
          .map((item) => (item as OrderItemModel).toJson()) // Cast is safe here
          .toList(),
      'subtotal': subtotal,
      'total': total,
      'paymentMethod': paymentMethod,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
