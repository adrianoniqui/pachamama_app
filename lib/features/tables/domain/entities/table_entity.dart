import 'package:equatable/equatable.dart';

/// Estado de una mesa en el restaurante
enum TableStatus {
  available, // Disponible para nuevos clientes
  occupied, // Ocupada con clientes
  reserved, // Reservada
}

/// Entidad que representa una mesa del restaurante
/// Contiene el estado actual y la referencia a la orden activa si existe
class TableEntity extends Equatable {
  final String id;
  final int number;
  final TableStatus status;
  final String? currentOrderId; // ID de la orden activa en esta mesa
  final DateTime? occupiedSince; // Cuándo se ocupó la mesa
  final DateTime updatedAt;

  const TableEntity({
    required this.id,
    required this.number,
    required this.status,
    this.currentOrderId,
    this.occupiedSince,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    number,
    status,
    currentOrderId,
    occupiedSince,
    updatedAt,
  ];

  /// Copia la entidad con campos modificados
  TableEntity copyWith({
    String? id,
    int? number,
    TableStatus? status,
    String? currentOrderId,
    DateTime? occupiedSince,
    DateTime? updatedAt,
  }) {
    return TableEntity(
      id: id ?? this.id,
      number: number ?? this.number,
      status: status ?? this.status,
      currentOrderId: currentOrderId ?? this.currentOrderId,
      occupiedSince: occupiedSince ?? this.occupiedSince,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
