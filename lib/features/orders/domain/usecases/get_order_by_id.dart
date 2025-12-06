import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

/// Obtiene una orden por su ID
class GetOrderById {
  final OrderRepository repository;

  GetOrderById(this.repository);

  Future<OrderEntity?> call(String id) async {
    if (id.isEmpty) {
      throw Exception('El ID de la orden es requerido');
    }

    return await repository.getOrderById(id);
  }
}
