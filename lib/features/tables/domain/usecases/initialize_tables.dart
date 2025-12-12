import '../repositories/table_repository.dart';

/// Use Case: Inicializar mesas en Firebase
/// Solo se ejecuta la primera vez para crear las mesas en la base de datos
class InitializeTables {
  final TableRepository repository;

  InitializeTables(this.repository);

  Future<void> call(int count) async {
    return await repository.initializeTables(count);
  }
}
