import 'package:equatable/equatable.dart';
import '../../domain/entities/table_entity.dart';

/// Eventos que la UI puede disparar para el TableBloc
abstract class TableEvent extends Equatable {
  const TableEvent();

  @override
  List<Object?> get props => [];
}

/// Evento: Empezar a escuchar cambios en las mesas
class WatchTablesEvent extends TableEvent {
  const WatchTablesEvent();
}

/// Evento: Actualizar el estado de una mesa
class UpdateTableStatusEvent extends TableEvent {
  final String tableId;
  final TableStatus status;
  final String? orderId;

  const UpdateTableStatusEvent({
    required this.tableId,
    required this.status,
    this.orderId,
  });

  @override
  List<Object?> get props => [tableId, status, orderId];
}

/// Evento: Inicializar mesas (primera vez)
class InitializeTablesEvent extends TableEvent {
  final int count;

  const InitializeTablesEvent(this.count);

  @override
  List<Object?> get props => [count];
}
