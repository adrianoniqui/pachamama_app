import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/table_entity.dart';
import '../../domain/usecases/watch_all_tables.dart';
import '../../domain/usecases/update_table_status.dart';
import '../../domain/usecases/initialize_tables.dart';
import 'table_event.dart';
import 'table_state.dart';

/// BLoC que gestiona el estado de las mesas en tiempo real
/// Conecta los eventos de la UI con los Use Cases del dominio
class TableBloc extends Bloc<TableEvent, TableState> {
  final WatchAllTables watchAllTables;
  final UpdateTableStatus updateTableStatus;
  final InitializeTables initializeTables;

  TableBloc({
    required this.watchAllTables,
    required this.updateTableStatus,
    required this.initializeTables,
  }) : super(const TableInitial()) {
    // Registrar handlers para cada tipo de evento
    on<WatchTablesEvent>(_onWatchTables);
    on<UpdateTableStatusEvent>(_onUpdateTableStatus);
    on<InitializeTablesEvent>(_onInitializeTables);
  }

  /// Handler para WatchTablesEvent
  /// Este es el CORAZÓN de la sincronización en tiempo real
  Future<void> _onWatchTables(
    WatchTablesEvent event,
    Emitter<TableState> emit,
  ) async {
    emit(const TableLoading());

    // emit.forEach() es un método ESPECIAL de BLoC
    // Escucha un Stream y emite un nuevo estado cada vez que el Stream emite datos
    // ¡Esto es lo que hace posible la sincronización en tiempo real!
    await emit.forEach<List<TableEntity>>(
      watchAllTables(), // ← Este Stream viene de Firebase .snapshots()
      onData: (tables) {
        // Cada vez que Firebase emite nuevos datos, esta función se ejecuta
        return TablesLoaded(tables);
      },
      onError: (error, stackTrace) {
        return TableError(error.toString());
      },
    );
  }

  /// Handler para UpdateTableStatusEvent
  /// Se ejecuta cuando se crea una orden o se libera una mesa
  Future<void> _onUpdateTableStatus(
    UpdateTableStatusEvent event,
    Emitter<TableState> emit,
  ) async {
    try {
      await updateTableStatus(event.tableId, event.status, event.orderId);
      emit(const TableOperationSuccess('Mesa actualizada'));

      // NO necesitamos emitir TablesLoaded aquí
      // El Stream de watchAllTables() lo hará automáticamente
    } catch (e) {
      emit(TableError(e.toString()));
    }
  }

  /// Handler para InitializeTablesEvent
  /// Solo se ejecuta al configurar el restaurante por primera vez
  Future<void> _onInitializeTables(
    InitializeTablesEvent event,
    Emitter<TableState> emit,
  ) async {
    emit(const TableLoading());
    try {
      await initializeTables(event.count);
      emit(const TableOperationSuccess('Mesas inicializadas correctamente'));
    } catch (e) {
      emit(TableError(e.toString()));
    }
  }
}
