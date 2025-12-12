import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

/// Use Case: Escuchar cambios en órdenes activas en tiempo real
/// Retorna un Stream que emite cada vez que hay cambios en las órdenes
class WatchActiveOrders {
  final OrderRepository repository;

  WatchActiveOrders(this.repository);

  Stream<List<OrderEntity>> call() {
    return repository.watchActiveOrders();
  }
}
