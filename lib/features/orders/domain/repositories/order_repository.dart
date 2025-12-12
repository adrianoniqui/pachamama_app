import '../entities/order_entity.dart';

/// Repositorio para gestión de órdenes
abstract class OrderRepository {
  /// Crea una nueva orden
  Future<void> createOrder(OrderEntity order);

  /// Obtiene una orden por ID
  Future<OrderEntity?> getOrderById(String id);

  /// Actualiza una orden existente
  Future<void> updateOrder(OrderEntity order);

  /// Elimina una orden por ID
  Future<void> deleteOrder(String id);

  /// Obtiene órdenes de una mesa específica
  Future<List<OrderEntity>> getOrdersByTable(String tableNumber);

  /// Obtiene órdenes por estado (pending, ready, paid, cancelled)
  Future<List<OrderEntity>> getOrdersByStatus(String status);

  /// Obtiene órdenes en un rango de fechas
  Future<List<OrderEntity>> getOrdersByDateRange(DateTime start, DateTime end);

  /// Obtiene órdenes activas (pending y ready)
  Future<List<OrderEntity>> getAllActiveOrders();

  /// Escucha cambios en órdenes activas en tiempo real
  /// Retorna un Stream que emite cada vez que cambian las órdenes en Firebase
  Stream<List<OrderEntity>> watchActiveOrders();

  /// Actualiza solo el estado de una orden
  Future<void> updateOrderStatus(String orderId, String newStatus);
}
