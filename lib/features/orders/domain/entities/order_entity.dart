import 'package:equatable/equatable.dart';
import 'order_item.dart';

/// Representa una orden completa del restaurante
///
/// Esta clase modela toda la información necesaria para gestionar
/// un pedido desde su creación hasta su pago y cierre.
///
/// **Responsabilidad**: Encapsular todos los datos de una orden completa
///
/// **Propósito en Arquitectura Limpia**:
/// - Es una entidad agregada (Aggregate Root)
/// - Coordina múltiples OrderItem
/// - Contiene reglas de negocio relacionadas con órdenes
/// - Sigue el Principio de Responsabilidad Única (SRP)
///
/// **Relación con OrderItem**:
/// OrderEntity es una composición de múltiples OrderItem.
/// Si OrderEntity se elimina, sus OrderItem también desaparecen.
///
/// **Uso de Equatable**:
/// Permite comparar dos OrderEntity basándose en sus valores.
/// Útil para detectar cambios y actualizar la UI reactivamente.
class OrderEntity extends Equatable {
  /// ID único de la orden en la base de datos
  final String id;

  /// Número de mesa asignada a esta orden
  final String tableNumber;

  /// Estado actual de la orden
  /// Valores posibles: 'pending', 'ready', 'paid', 'cancelled'
  final String status;

  /// Lista de ítems que componen esta orden
  /// Cada ítem representa un producto con su cantidad y precio
  final List<OrderItem> items;

  /// Subtotal sin impuestos ni cargos adicionales
  final double subtotal;

  /// Total final incluyendo impuestos y cargos
  final double total;

  /// Método de pago utilizado (efectivo, tarjeta, transferencia, etc.)
  final String paymentMethod;

  /// ID del usuario que creó la orden (mesero/administrador)
  final String createdBy;

  /// Fecha y hora de creación de la orden
  final DateTime createdAt;

  /// Fecha y hora de última actualización
  final DateTime updatedAt;

  const OrderEntity({
    required this.id,
    required this.tableNumber,
    required this.status,
    required this.items,
    required this.subtotal,
    required this.total,
    required this.paymentMethod,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Define qué propiedades se usan para comparar dos OrderEntity
  ///
  /// Equatable usa esta lista para implementar == y hashCode.
  /// Dos OrderEntity son iguales si todos estos valores coinciden.
  @override
  List<Object?> get props => [
    id,
    tableNumber,
    status,
    items,
    subtotal,
    total,
    paymentMethod,
    createdBy,
    createdAt,
    updatedAt,
  ];
}
