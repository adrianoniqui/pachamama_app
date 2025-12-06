import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

/// Obtiene órdenes filtradas por estado
class GetOrdersByStatus {
  final OrderRepository repository;

  GetOrdersByStatus(this.repository);

  Future<List<OrderEntity>> call(String status) async {
    // Validar estados válidos
    const validStatuses = ['pending', 'ready', 'paid', 'cancelled'];
    if (!validStatuses.contains(status)) {
      throw Exception('Estado inválido. Debe ser: ${validStatuses.join(", ")}');
    }

    return await repository.getOrdersByStatus(status);
  }
}
