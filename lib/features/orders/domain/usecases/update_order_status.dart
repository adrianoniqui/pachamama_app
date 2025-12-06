import '../repositories/order_repository.dart';

/// Actualiza solo el estado de una orden
class UpdateOrderStatus {
  final OrderRepository repository;

  UpdateOrderStatus(this.repository);

  Future<void> call(String orderId, String newStatus) async {
    if (orderId.isEmpty) {
      throw Exception('El ID de la orden es requerido');
    }

    // Validar estados válidos
    const validStatuses = ['pending', 'ready', 'paid', 'cancelled'];
    if (!validStatuses.contains(newStatus)) {
      throw Exception('Estado inválido. Debe ser: ${validStatuses.join(", ")}');
    }

    await repository.updateOrderStatus(orderId, newStatus);
  }
}
