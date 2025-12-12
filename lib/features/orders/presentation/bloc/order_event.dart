import 'package:equatable/equatable.dart';
import '../../domain/entities/order_entity.dart';

/// Eventos que la UI puede disparar
abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

/// Crear nueva orden
class CreateOrderEvent extends OrderEvent {
  final OrderEntity order;

  const CreateOrderEvent(this.order);

  @override
  List<Object?> get props => [order];
}

/// Actualizar orden existente
class UpdateOrderEvent extends OrderEvent {
  final OrderEntity order;

  const UpdateOrderEvent(this.order);

  @override
  List<Object?> get props => [order];
}

/// Cargar orden por ID
class LoadOrderByIdEvent extends OrderEvent {
  final String orderId;

  const LoadOrderByIdEvent(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

/// Cargar órdenes de una mesa
class LoadOrdersByTableEvent extends OrderEvent {
  final String tableNumber;

  const LoadOrdersByTableEvent(this.tableNumber);

  @override
  List<Object?> get props => [tableNumber];
}

/// Cargar órdenes por estado
class LoadOrdersByStatusEvent extends OrderEvent {
  final String status;

  const LoadOrdersByStatusEvent(this.status);

  @override
  List<Object?> get props => [status];
}

/// Cargar órdenes activas (snapshot único)
class LoadActiveOrdersEvent extends OrderEvent {
  const LoadActiveOrdersEvent();
}

/// Escuchar cambios en órdenes activas en tiempo real
class WatchActiveOrdersEvent extends OrderEvent {
  const WatchActiveOrdersEvent();
}

/// Actualizar solo el estado de una orden
class UpdateOrderStatusEvent extends OrderEvent {
  final String orderId;
  final String newStatus;

  const UpdateOrderStatusEvent(this.orderId, this.newStatus);

  @override
  List<Object?> get props => [orderId, newStatus];
}

/// Eliminar orden
class DeleteOrderEvent extends OrderEvent {
  final String orderId;

  const DeleteOrderEvent(this.orderId);

  @override
  List<Object?> get props => [orderId];
}
