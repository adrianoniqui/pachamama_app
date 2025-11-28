import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final FirebaseFirestore _firestore;

  ProductRepositoryImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<List<Product>> getProducts() async {
    try {
      final snapshot = await _firestore.collection('products').get();
      return snapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener productos: $e');
    }
  }

  @override
  Future<Product?> getProductById(String id) async {
    try {
      final doc = await _firestore.collection('products').doc(id).get();
      if (doc.exists) {
        return ProductModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener el producto: $e');
    }
  }

  @override
  Future<void> createProduct(Product product) async {
    try {
      // Convertimos la entidad Product a ProductModel para poder usar toJson
      final productModel = ProductModel(
        id: product
            .id, // Firestore generará un ID si este está vacío, pero aquí asumimos que manejamos el ID o dejamos que firestore lo cree si usamos .add()
        // Nota: Si queremos que Firestore genere el ID, usaríamos .add() y luego actualizaríamos el modelo.
        // Pero para mantenerlo simple y consistente con el modelo, usaremos .doc(id).set() si el ID ya existe o .add() si no.
        // En este caso, asumiremos que si el ID viene vacío es nuevo, pero Product requiere ID.
        // Estrategia común: Generar ID antes o dejar que Firestore lo haga.
        // Para este ejemplo, usaremos el ID del producto.
        name: product.name,
        description: product.description,
        price: product.price,
        category: product.category,
        imageUrl: product.imageUrl,
        isAvailable: product.isAvailable,
        stock: product.stock,
      );

      await _firestore
          .collection('products')
          .doc(product.id)
          .set(productModel.toJson());
    } catch (e) {
      throw Exception('Error al crear el producto: $e');
    }
  }

  @override
  Future<void> updateProduct(Product product) async {
    try {
      final productModel = ProductModel(
        id: product.id,
        name: product.name,
        description: product.description,
        price: product.price,
        category: product.category,
        imageUrl: product.imageUrl,
        isAvailable: product.isAvailable,
        stock: product.stock,
      );

      await _firestore
          .collection('products')
          .doc(product.id)
          .update(productModel.toJson());
    } catch (e) {
      throw Exception('Error al actualizar el producto: $e');
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    try {
      await _firestore.collection('products').doc(id).delete();
    } catch (e) {
      throw Exception('Error al eliminar el producto: $e');
    }
  }
}
