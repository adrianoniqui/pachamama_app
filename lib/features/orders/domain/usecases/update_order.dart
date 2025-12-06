import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

/// Actualiza una orden existente
class UpdateOrder {
  final OrderRepository repository;

  UpdateOrder(this.repository);

  Future<void> call(OrderEntity order) async {
    // Validaciones de negocio
    if (order.id.isEmpty) {
      throw Exception('El ID de la orden es requerido');
    }

    if (order.items.isEmpty) {
      throw Exception('La orden debe tener al menos un item');
    }

    if (order.total <= 0) {
      throw Exception('El total debe ser mayor a 0');
    }

    // Delegar al repository
    await repository.updateOrder(order);
  }
}
