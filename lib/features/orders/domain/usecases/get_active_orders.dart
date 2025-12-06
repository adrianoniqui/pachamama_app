import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

/// Obtiene todas las órdenes activas (pending y ready)
class GetActiveOrders {
  final OrderRepository repository;

  GetActiveOrders(this.repository);

  Future<List<OrderEntity>> call() async {
    return await repository.getAllActiveOrders();
  }
}
