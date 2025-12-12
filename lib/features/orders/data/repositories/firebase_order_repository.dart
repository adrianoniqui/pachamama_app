import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../models/order_model.dart';
import '../models/order_item_model.dart';

/// Implementación del OrderRepository usando Firebase Firestore
///
/// Convierte entre OrderEntity (domain) ↔️ Firebase JSON
/// y ejecuta operaciones CRUD + queries especializadas
class FirebaseOrderRepository implements OrderRepository {
  final FirebaseFirestore _firestore;
  final String _collection = 'orders';

  /// Constructor con dependency injection
  /// Si firestore es null, usa FirebaseFirestore.instance
  FirebaseOrderRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  // ========================================
  // CRUD Básico
  // ========================================

  @override
  Future<void> createOrder(OrderEntity order) async {
    try {
      final orderModel = _entityToModel(order);
      final json = orderModel.toJson();
      await _firestore.collection(_collection).doc(order.id).set(json);
    } catch (e) {
      throw Exception('Error al crear la orden: $e');
    }
  }

  @override
  Future<OrderEntity?> getOrderById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (!doc.exists) return null;
      return OrderModel.fromSnapshot(doc);
    } catch (e) {
      throw Exception('Error al obtener la orden: $e');
    }
  }

  @override
  Future<void> updateOrder(OrderEntity order) async {
    try {
      final orderModel = _entityToModel(order);
      await _firestore
          .collection(_collection)
          .doc(order.id)
          .update(orderModel.toJson());
    } catch (e) {
      throw Exception('Error al actualizar la orden: $e');
    }
  }

  @override
  Future<void> deleteOrder(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      throw Exception('Error al eliminar la orden: $e');
    }
  }

  // Consultas Especializadas

  @override
  Future<List<OrderEntity>> getOrdersByTable(String tableNumber) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('tableNumber', isEqualTo: tableNumber)
          .get();
      return _snapshotToList(snapshot);
    } catch (e) {
      throw Exception('Error al obtener órdenes por mesa: $e');
    }
  }

  @override
  Future<List<OrderEntity>> getOrdersByStatus(String status) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('status', isEqualTo: status)
          .get();

      return _snapshotToList(snapshot);
    } catch (e) {
      throw Exception('Error al obtener órdenes por estado: $e');
    }
  }

  @override
  Future<List<OrderEntity>> getOrdersByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('createdAt', isLessThan: Timestamp.fromDate(end))
          .get();

      return _snapshotToList(snapshot);
    } catch (e) {
      throw Exception('Error al obtener órdenes por rango de fechas: $e');
    }
  }

  @override
  Future<List<OrderEntity>> getAllActiveOrders() async {
    try {
      final snapshot = await _firestore.collection(_collection).get();
      final allOrders = _snapshotToList(snapshot);
      return allOrders.where((order) {
        return order.status != 'paid' && order.status != 'cancelled';
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener órdenes activas: $e');
    }
  }

  @override
  Stream<List<OrderEntity>> watchActiveOrders() {
    // snapshots() crea un Stream que emite automáticamente cuando cambian los datos
    // Este es el CORAZÓN de la sincronización en tiempo real
    return _firestore
        .collection(_collection)
        .where('status', whereIn: ['pending', 'ready', 'in_progress'])
        .orderBy('createdAt', descending: true)
        .snapshots() // ← CLAVE: Stream en lugar de Future
        .map((snapshot) {
          // Convertir cada documento a OrderEntity
          return snapshot.docs
              .map((doc) => OrderModel.fromSnapshot(doc))
              .toList();
        });
  }

  // Operaciones Específicas

  @override
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _firestore.collection(_collection).doc(orderId).update({
        'status': newStatus,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Error al actualizar el estado de la orden: $e');
    }
  }

  // Métodos Auxiliares Privados

  /// Convierte `OrderEntity` → `OrderModel`
  OrderModel _entityToModel(OrderEntity order) {
    final itemModels = order.items
        .map(
          (item) => OrderItemModel(
            productId: item.productId,
            name: item.name,
            quantity: item.quantity,
            price: item.price,
            notes: item.notes,
          ),
        )
        .toList();

    return OrderModel(
      id: order.id,
      tableNumber: order.tableNumber,
      status: order.status,
      items: itemModels,
      subtotal: order.subtotal,
      total: order.total,
      paymentMethod: order.paymentMethod,
      createdBy: order.createdBy,
      createdAt: order.createdAt,
      updatedAt: order.updatedAt,
    );
  }

  /// Convierte `QuerySnapshot` → `List<OrderEntity>`
  List<OrderEntity> _snapshotToList(QuerySnapshot snapshot) {
    return snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList();
  }
}
