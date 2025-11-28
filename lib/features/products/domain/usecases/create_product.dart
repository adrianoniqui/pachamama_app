import '../../../../core/domain/entities/product.dart';
import '../repositories/product_repository.dart';

class CreateProduct {
  final ProductRepository repository;

  CreateProduct(this.repository);

  Future<void> call(Product product) async {
    // Lógica de Negocio Pura (Validaciones)
    if (product.name.isEmpty) {
      throw Exception('El nombre del producto no puede estar vacío');
    }
    if (product.price <= 0) {
      throw Exception('El precio debe ser mayor a 0');
    }

    // Si pasa las validaciones, llamamos al repositorio (Data)
    return repository.createProduct(product);
  }
}
