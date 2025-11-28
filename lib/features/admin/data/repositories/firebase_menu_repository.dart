import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/domain/entities/product.dart';
import '../../domain/repositories/menu_repository.dart';

class FirebaseMenuRepository implements MenuRepository {
  final FirebaseFirestore _firestore;

  FirebaseMenuRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<List<Product>> getProducts() {
    return _firestore.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Product.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  @override
  Future<void> addProduct(Product product) async {
    // Usamos el ID del producto si existe, o dejamos que Firestore genere uno
    // Pero como es 'add', generalmente dejamos que Firestore genere el ID.
    // Sin embargo, mi modelo Product tiene un ID requerido.
    // Estrategia: Al crear un producto nuevo en la UI, le daremos un ID temporal vacío o null,
    // y aquí al guardar, usamos .add() y luego actualizamos el objeto si fuera necesario,
    // o simplemente guardamos los datos sin el ID (el ID es la key del documento).

    await _firestore.collection('products').add({
      'name': product.name,
      'price': product.price,
      'category': product.category,
      'isAvailable': product.isAvailable,
      'imageUrl': product.imageUrl,
    });
  }

  @override
  Future<void> updateProduct(Product product) async {
    await _firestore.collection('products').doc(product.id).update({
      'name': product.name,
      'price': product.price,
      'category': product.category,
      'isAvailable': product.isAvailable,
      'imageUrl': product.imageUrl,
    });
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _firestore.collection('products').doc(productId).delete();
  }
}
