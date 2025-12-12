import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/create_order.dart';
import '../../domain/usecases/update_order.dart';
import '../../domain/usecases/get_order_by_id.dart';
import '../../domain/usecases/delete_order.dart';
import '../../domain/usecases/get_orders_by_table.dart';
import '../../domain/usecases/get_orders_by_status.dart';
import '../../domain/usecases/get_active_orders.dart';
import '../../domain/usecases/watch_active_orders.dart';
import '../../domain/usecases/update_order_status.dart';
import 'order_event.dart';
import 'order_state.dart';

/// BLoC que conecta eventos de UI con use cases
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final CreateOrder createOrder;
  final UpdateOrder updateOrder;
  final GetOrderById getOrderById;
  final DeleteOrder deleteOrder;
  final GetOrdersByTable getOrdersByTable;
  final GetOrdersByStatus getOrdersByStatus;
  final GetActiveOrders getActiveOrders;
  final WatchActiveOrders watchActiveOrders;
  final UpdateOrderStatus updateOrderStatus;

  OrderBloc({
    required this.createOrder,
    required this.updateOrder,
    required this.getOrderById,
    required this.deleteOrder,
    required this.getOrdersByTable,
    required this.getOrdersByStatus,
    required this.getActiveOrders,
    required this.watchActiveOrders,
    required this.updateOrderStatus,
  }) : super(const OrderInitial()) {
    on<CreateOrderEvent>(_onCreateOrder);
    on<UpdateOrderEvent>(_onUpdateOrder);
    on<LoadOrderByIdEvent>(_onLoadOrderById);
    on<DeleteOrderEvent>(_onDeleteOrder);
    on<LoadOrdersByTableEvent>(_onLoadOrdersByTable);
    on<LoadOrdersByStatusEvent>(_onLoadOrdersByStatus);
    on<LoadActiveOrdersEvent>(_onLoadActiveOrders);
    on<WatchActiveOrdersEvent>(_onWatchActiveOrders);
    on<UpdateOrderStatusEvent>(_onUpdateOrderStatus);
  }

  Future<void> _onCreateOrder(
    CreateOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      await createOrder(event.order);
      emit(const OrderOperationSuccess('Orden creada exitosamente'));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _onUpdateOrder(
    UpdateOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      await updateOrder(event.order);
      emit(const OrderOperationSuccess('Orden actualizada exitosamente'));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _onLoadOrderById(
    LoadOrderByIdEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      final order = await getOrderById(event.orderId);
      if (order != null) {
        emit(OrderLoaded(order));
      } else {
        emit(const OrderError('Orden no encontrada'));
      }
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _onDeleteOrder(
    DeleteOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      await deleteOrder(event.orderId);
      emit(const OrderOperationSuccess('Orden eliminada exitosamente'));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _onLoadOrdersByTable(
    LoadOrdersByTableEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      final orders = await getOrdersByTable(event.tableNumber);
      emit(OrdersListLoaded(orders));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _onLoadOrdersByStatus(
    LoadOrdersByStatusEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      final orders = await getOrdersByStatus(event.status);
      emit(OrdersListLoaded(orders));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _onLoadActiveOrders(
    LoadActiveOrdersEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      final orders = await getActiveOrders();
      emit(OrdersListLoaded(orders));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  /// Handler para WatchActiveOrdersEvent
  /// Este es el CORAZÓN de la sincronización en tiempo real
  /// emit.forEach() escucha un Stream y emite un nuevo estado cada vez que el Stream emite datos
  Future<void> _onWatchActiveOrders(
    WatchActiveOrdersEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());

    await emit.forEach<List<OrderEntity>>(
      watchActiveOrders(), // ← Stream de Firebase
      onData: (orders) {
        // Cada vez que Firebase emite nuevos datos, esta función se ejecuta
        return OrdersListLoaded(orders);
      },
      onError: (error, stackTrace) {
        return OrderError(error.toString());
      },
    );
  }

  Future<void> _onUpdateOrderStatus(
    UpdateOrderStatusEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      await updateOrderStatus(event.orderId, event.newStatus);
      emit(const OrderOperationSuccess('Estado actualizado exitosamente'));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }
}
