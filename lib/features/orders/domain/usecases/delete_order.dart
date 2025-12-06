import '../repositories/order_repository.dart';

/// Elimina/cancela una orden
class DeleteOrder {
  final OrderRepository repository;

  DeleteOrder(this.repository);

  Future<void> call(String id) async {
    if (id.isEmpty) {
      throw Exception('El ID de la orden es requerido');
    }

    await repository.deleteOrder(id);
  }
}
