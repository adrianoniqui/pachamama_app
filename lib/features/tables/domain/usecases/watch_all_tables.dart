import '../entities/table_entity.dart';
import '../repositories/table_repository.dart';

/// Use Case: Escuchar cambios en todas las mesas en tiempo real
/// Retorna un Stream que emite cada vez que hay cambios en Firebase
class WatchAllTables {
  final TableRepository repository;

  WatchAllTables(this.repository);

  Stream<List<TableEntity>> call() {
    return repository.watchAllTables();
  }
}
