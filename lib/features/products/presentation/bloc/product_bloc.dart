import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_products.dart';
import 'product_event.dart';
import 'product_state.dart';

/// BLoC para gestionar productos
/// Carga productos desde Firebase y permite filtrar por categoría
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts getProducts;

  ProductBloc({required this.getProducts}) : super(const ProductInitial()) {
    on<LoadProductsEvent>(_onLoadProducts);
    on<FilterProductsByCategory>(_onFilterByCategory);
  }

  /// Handler para LoadProductsEvent
  /// Carga todos los productos desde Firebase
  Future<void> _onLoadProducts(
    LoadProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    try {
      final products = await getProducts();
      emit(ProductsLoaded(products));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  /// Handler para FilterProductsByCategory
  /// Filtra productos ya cargados por categoría
  Future<void> _onFilterByCategory(
    FilterProductsByCategory event,
    Emitter<ProductState> emit,
  ) async {
    // Si el estado actual tiene productos, filtrar
    if (state is ProductsLoaded) {
      final currentProducts = (state as ProductsLoaded).products;
      final filtered = currentProducts
          .where((p) => p.category == event.category)
          .toList();
      emit(ProductsLoaded(filtered));
    } else {
      // Si no hay productos cargados, cargar primero
      emit(const ProductLoading());
      try {
        final allProducts = await getProducts();
        final filtered = allProducts
            .where((p) => p.category == event.category)
            .toList();
        emit(ProductsLoaded(filtered));
      } catch (e) {
        emit(ProductError(e.toString()));
      }
    }
  }
}
