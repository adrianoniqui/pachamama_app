import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';
import '../../../printer/domain/repositories/printer_repository.dart';

/// Crea una nueva orden en el sistema
class CreateOrder {
  final OrderRepository repository;
  final PrinterRepository printerRepository;

  CreateOrder(this.repository, this.printerRepository);

  Future<void> call(OrderEntity order) async {
    // Validaciones de negocio
    if (order.items.isEmpty) {
      throw Exception('La orden debe tener al menos un item');
    }

    if (order.tableNumber.isEmpty) {
      throw Exception('Debe especificar el número de mesa');
    }

    if (order.total <= 0) {
      throw Exception('El total debe ser mayor a 0');
    }

    // Delegar al repository
    await repository.createOrder(order);

    // Intentar imprimir ticket (no falla si impresora no conectada)
    try {
      final isConnected = await printerRepository.isConnected();
      if (isConnected) {
        await printerRepository.printTicket(order);
      }
    } catch (e) {
      // Si falla la impresión, no afecta la creación de la orden
      print('Error al imprimir: $e');
    }
  }
}
