import '../../../../core/domain/entities/product.dart';

abstract class MenuRepository {
  // Obtener todos los productos (Stream para tiempo real)
  Stream<List<Product>> getProducts();

  // Añadir un nuevo producto
  Future<void> addProduct(Product product);

  // Actualizar un producto existente
  Future<void> updateProduct(Product product);

  // Eliminar un producto
  Future<void> deleteProduct(String productId);
}
