import 'package:equatable/equatable.dart';

/// Ítem individual de una orden con producto, cantidad, precio y notas.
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
  double get total => quantity * price;

  @override
  List<Object?> get props => [productId, name, quantity, price, notes];
}
