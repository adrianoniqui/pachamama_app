import 'package:equatable/equatable.dart';
import '../../domain/entities/table_entity.dart';

/// Estados posibles del TableBloc que la UI puede mostrar
abstract class TableState extends Equatable {
  const TableState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial - Aún no se han cargado mesas
class TableInitial extends TableState {
  const TableInitial();
}

/// Estado de carga - Se están obteniendo las mesas
class TableLoading extends TableState {
  const TableLoading();
}

/// Estado de éxito - Mesas cargadas y listas para mostrar
class TablesLoaded extends TableState {
  final List<TableEntity> tables;

  const TablesLoaded(this.tables);

  @override
  List<Object?> get props => [tables];
}

/// Estado de error - Algo salió mal al cargar/actualizar
class TableError extends TableState {
  final String message;

  const TableError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Estado de operación exitosa - Se actualizó una mesa
class TableOperationSuccess extends TableState {
  final String message;

  const TableOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}
