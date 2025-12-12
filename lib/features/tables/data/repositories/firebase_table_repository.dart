import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/table_entity.dart';
import '../../domain/repositories/table_repository.dart';
import '../models/table_model.dart';

/// Implementación de TableRepository usando Firebase Firestore
/// Esta clase maneja toda la lógica de acceso a datos de mesas
class FirebaseTableRepository implements TableRepository {
  final FirebaseFirestore _firestore;
  final String _collection = 'tables';

  FirebaseTableRepository(this._firestore);

  @override
  Stream<List<TableEntity>> watchAllTables() {
    // snapshots() crea un Stream que emite cada vez que cambian los datos
    // Esto permite sincronización en TIEMPO REAL
    return _firestore
        .collection(_collection)
        .orderBy('number') // Ordena por número de mesa
        .snapshots() // ← CLAVE: Esto crea el Stream
        .map((snapshot) {
          // Convierte cada documento de Firebase a TableEntity
          return snapshot.docs.map((doc) {
            return TableModel.fromMap(doc.data(), doc.id);
          }).toList();
        });
  }

  @override
  Future<void> updateTableStatus(
    String tableId,
    TableStatus status,
    String? orderId,
  ) async {
    try {
      final updates = <String, dynamic>{
        'status': status.name,
        'currentOrderId': orderId,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Si la mesa pasa a ocupada, registrar cuándo
      if (status == TableStatus.occupied) {
        updates['occupiedSince'] = FieldValue.serverTimestamp();
      } else {
        // Si se libera, limpiar el timestamp
        updates['occupiedSince'] = null;
      }

      await _firestore.collection(_collection).doc(tableId).update(updates);
    } catch (e) {
      throw Exception('Error al actualizar estado de mesa: $e');
    }
  }

  @override
  Future<TableEntity?> getTableByNumber(int number) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('number', isEqualTo: number)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return null;
      }

      final doc = snapshot.docs.first;
      return TableModel.fromMap(doc.data(), doc.id);
    } catch (e) {
      throw Exception('Error al obtener mesa por número: $e');
    }
  }

  @override
  Future<void> initializeTables(int count) async {
    try {
      // Verificar si ya existen mesas
      final existing = await _firestore.collection(_collection).get();
      if (existing.docs.isNotEmpty) {
        return; // Ya están inicializadas
      }

      // Crear mesas iniciales
      final batch = _firestore.batch();
      for (int i = 1; i <= count; i++) {
        final docRef = _firestore.collection(_collection).doc();
        final table = TableModel(
          id: docRef.id,
          number: i,
          status: TableStatus.available,
          updatedAt: DateTime.now(),
        );
        batch.set(docRef, table.toMap());
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Error al inicializar mesas: $e');
    }
  }
}
