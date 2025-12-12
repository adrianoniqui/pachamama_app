import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/table_entity.dart';

/// Modelo de datos para convertir entre Firebase y TableEntity
/// Extiende TableEntity para reutilizar la lógica de dominio
class TableModel extends TableEntity {
  const TableModel({
    required super.id,
    required super.number,
    required super.status,
    super.currentOrderId,
    super.occupiedSince,
    required super.updatedAt,
  });

  /// Convierte un Map de Firebase a TableModel
  factory TableModel.fromMap(Map<String, dynamic> map, String id) {
    return TableModel(
      id: id,
      number: map['number'] as int,
      status: _parseStatus(map['status'] as String),
      currentOrderId: map['currentOrderId'] as String?,
      occupiedSince: map['occupiedSince'] != null
          ? (map['occupiedSince'] as Timestamp).toDate()
          : null,
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  /// Convierte TableEntity a Map para Firebase
  Map<String, dynamic> toMap() {
    return {
      'number': number,
      'status': status.name,
      'currentOrderId': currentOrderId,
      'occupiedSince': occupiedSince != null
          ? Timestamp.fromDate(occupiedSince!)
          : null,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Convierte TableEntity a TableModel
  factory TableModel.fromEntity(TableEntity entity) {
    return TableModel(
      id: entity.id,
      number: entity.number,
      status: entity.status,
      currentOrderId: entity.currentOrderId,
      occupiedSince: entity.occupiedSince,
      updatedAt: entity.updatedAt,
    );
  }

  /// Parsea el string de estado a enum TableStatus
  static TableStatus _parseStatus(String status) {
    switch (status) {
      case 'available':
        return TableStatus.available;
      case 'occupied':
        return TableStatus.occupied;
      case 'reserved':
        return TableStatus.reserved;
      default:
        return TableStatus.available;
    }
  }
}
