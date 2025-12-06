import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

/// Obtiene todas las órdenes de una mesa específica
class GetOrdersByTable {
  final OrderRepository repository;

  GetOrdersByTable(this.repository);

  Future<List<OrderEntity>> call(String tableNumber) async {
    if (tableNumber.isEmpty) {
      throw Exception('El número de mesa es requerido');
    }

    return await repository.getOrdersByTable(tableNumber);
  }
}
