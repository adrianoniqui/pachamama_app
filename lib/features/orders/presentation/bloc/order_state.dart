import 'package:equatable/equatable.dart';
import '../../domain/entities/order_entity.dart';

/// Estados posibles de la UI
abstract class OrderState extends Equatable {
  const OrderState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class OrderInitial extends OrderState {
  const OrderInitial();
}

/// Cargando datos
class OrderLoading extends OrderState {
  const OrderLoading();
}

/// Orden única cargada exitosamente
class OrderLoaded extends OrderState {
  final OrderEntity order;

  const OrderLoaded(this.order);

  @override
  List<Object?> get props => [order];
}

/// Lista de órdenes cargada exitosamente
class OrdersListLoaded extends OrderState {
  final List<OrderEntity> orders;

  const OrdersListLoaded(this.orders);

  @override
  List<Object?> get props => [orders];
}

/// Operación exitosa (crear, actualizar, eliminar)
class OrderOperationSuccess extends OrderState {
  final String message;

  const OrderOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

/// Error en cualquier operación
class OrderError extends OrderState {
  final String message;

  const OrderError(this.message);

  @override
  List<Object?> get props => [message];
}
