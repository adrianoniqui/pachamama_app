import 'package:equatable/equatable.dart';

/// Eventos que la UI puede disparar al ProductBloc
abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

/// Evento: Cargar todos los productos
class LoadProductsEvent extends ProductEvent {
  const LoadProductsEvent();
}

/// Evento: Filtrar productos por categoría
class FilterProductsByCategory extends ProductEvent {
  final String category;

  const FilterProductsByCategory(this.category);

  @override
  List<Object?> get props => [category];
}
