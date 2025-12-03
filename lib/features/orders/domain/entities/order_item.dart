import 'package:equatable/equatable.dart';

/// Representa un ítem individual dentro de una orden
///
/// Esta clase modela un producto que ha sido agregado a una orden,
/// incluyendo su cantidad, precio y notas especiales.
///
/// **Responsabilidad**: Encapsular los datos de un producto seleccionado
///
/// **Propósito en Arquitectura Limpia**:
/// - Es una entidad de valor (Value Object) reutilizable
/// - Puede usarse en múltiples contextos (órdenes, carritos, etc.)
/// - Sigue el Principio de Responsabilidad Única (SRP)
///
/// **Uso de Equatable**:
/// Permite comparar dos OrderItem basándose en sus valores,
/// no en su referencia en memoria. Útil para detectar cambios en listas.
class OrderItem extends Equatable {
  /// ID único del producto en el catálogo
  final String productId;

  /// Nombre del producto para mostrar
  final String name;

  /// Cantidad de unidades ordenadas
  final int quantity;

  /// Precio unitario del producto
  final double price;

  /// Notas especiales o personalizaciones (ej: "sin cebolla")
  final String notes;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.price,
    this.notes = '',
  });

  /// Calcula el total de este ítem (precio × cantidad)
  ///
  /// Este getter computed permite obtener el total sin almacenarlo,
  /// evitando inconsistencias si quantity o price cambian.
  double get total => quantity * price;

  /// Define qué propiedades se usan para comparar dos OrderItem
  ///
  /// Equatable usa esta lista para implementar == y hashCode.
  /// Dos OrderItem son iguales si todos estos valores coinciden.
  @override
  List<Object?> get props => [productId, name, quantity, price, notes];
}
