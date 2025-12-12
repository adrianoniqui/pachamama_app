import '../entities/table_entity.dart';

/// Repositorio abstracto para mesas
/// Define el contrato que debe implementar cualquier fuente de datos
abstract class TableRepository {
  /// Stream que emite la lista completa de mesas cada vez que cambian
  /// Se actualiza automáticamente cuando hay cambios en Firebase
  Stream<List<TableEntity>> watchAllTables();

  /// Actualiza el estado de una mesa
  /// [tableId] - ID de la mesa a actualizar
  /// [status] - Nuevo estado (available, occupied, reserved)
  /// [orderId] - ID de la orden asociada (null si es available)
  Future<void> updateTableStatus(
    String tableId,
    TableStatus status,
    String? orderId,
  );

  /// Obtiene una mesa específica por su número
  Future<TableEntity?> getTableByNumber(int number);

  /// Inicializa las mesas en Firebase si no existen
  /// Útil para la configuración inicial del restaurante
  Future<void> initializeTables(int count);
}
