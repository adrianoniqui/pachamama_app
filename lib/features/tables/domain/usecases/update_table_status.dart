import '../entities/table_entity.dart';
import '../repositories/table_repository.dart';

/// Use Case: Actualizar el estado de una mesa
/// Se usa cuando se crea/completa una orden o se libera una mesa
class UpdateTableStatus {
  final TableRepository repository;

  UpdateTableStatus(this.repository);

  Future<void> call(String tableId, TableStatus status, String? orderId) async {
    return await repository.updateTableStatus(tableId, status, orderId);
  }
}
