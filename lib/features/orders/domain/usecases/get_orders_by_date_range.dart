import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

/// Obtiene órdenes en un rango de fechas
class GetOrdersByDateRange {
  final OrderRepository repository;

  GetOrdersByDateRange(this.repository);

  Future<List<OrderEntity>> call(DateTime start, DateTime end) async {
    // Validar que la fecha de inicio sea antes que la final
    if (start.isAfter(end)) {
      throw Exception('La fecha de inicio debe ser anterior a la fecha final');
    }

    // Validar que no sea un rango muy grande (opcional)
    final difference = end.difference(start).inDays;
    if (difference > 365) {
      throw Exception('El rango de fechas no puede ser mayor a 1 año');
    }

    return await repository.getOrdersByDateRange(start, end);
  }
}
