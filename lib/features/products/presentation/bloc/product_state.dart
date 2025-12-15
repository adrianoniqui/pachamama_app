import 'package:equatable/equatable.dart';
import '../../../../core/domain/entities/product.dart';

/// Estados posibles del ProductBloc
abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial - Aún no se han cargado productos
class ProductInitial extends ProductState {
  const ProductInitial();
}

/// Estado de carga - Se están obteniendo productos
class ProductLoading extends ProductState {
  const ProductLoading();
}

/// Estado de éxito - Productos cargados
class ProductsLoaded extends ProductState {
  final List<Product> products;

  const ProductsLoaded(this.products);

  @override
  List<Object?> get props => [products];
}

/// Estado de error - Algo salió mal
class ProductError extends ProductState {
  final String message;

  const ProductError(this.message);

  @override
  List<Object?> get props => [message];
}
