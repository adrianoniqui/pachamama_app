import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/domain/entities/product.dart';
import '../../domain/repositories/menu_repository.dart';

// Events
abstract class MenuEvent extends Equatable {
  const MenuEvent();
  @override
  List<Object> get props => [];
}

class LoadProducts extends MenuEvent {}

class AddProduct extends MenuEvent {
  final Product product;
  const AddProduct(this.product);
  @override
  List<Object> get props => [product];
}

class UpdateProduct extends MenuEvent {
  final Product product;
  const UpdateProduct(this.product);
  @override
  List<Object> get props => [product];
}

class DeleteProduct extends MenuEvent {
  final String productId;
  const DeleteProduct(this.productId);
  @override
  List<Object> get props => [productId];
}

class ProductsUpdated extends MenuEvent {
  final List<Product> products;
  const ProductsUpdated(this.products);
  @override
  List<Object> get props => [products];
}

// States
abstract class MenuState extends Equatable {
  const MenuState();
  @override
  List<Object> get props => [];
}

class MenuInitial extends MenuState {}

class MenuLoading extends MenuState {}

class MenuLoaded extends MenuState {
  final List<Product> products;
  const MenuLoaded(this.products);
  @override
  List<Object> get props => [products];
}

class MenuError extends MenuState {
  final String message;
  const MenuError(this.message);
  @override
  List<Object> get props => [message];
}

// Bloc
class MenuBloc extends Bloc<MenuEvent, MenuState> {
  final MenuRepository _menuRepository;
  StreamSubscription? _productsSubscription;

  MenuBloc({required MenuRepository menuRepository})
    : _menuRepository = menuRepository,
      super(MenuInitial()) {
    on<LoadProducts>(_onLoadProducts);
    on<ProductsUpdated>(_onProductsUpdated);
    on<AddProduct>(_onAddProduct);
    on<UpdateProduct>(_onUpdateProduct);
    on<DeleteProduct>(_onDeleteProduct);
  }

  void _onLoadProducts(LoadProducts event, Emitter<MenuState> emit) {
    emit(MenuLoading());
    _productsSubscription?.cancel();
    _productsSubscription = _menuRepository.getProducts().listen(
      (products) => add(ProductsUpdated(products)),
      onError: (error) => emit(MenuError(error.toString())),
    );
  }

  void _onProductsUpdated(ProductsUpdated event, Emitter<MenuState> emit) {
    emit(MenuLoaded(event.products));
  }

  Future<void> _onAddProduct(AddProduct event, Emitter<MenuState> emit) async {
    try {
      await _menuRepository.addProduct(event.product);
    } catch (e) {
      emit(MenuError(e.toString()));
    }
  }

  Future<void> _onUpdateProduct(
    UpdateProduct event,
    Emitter<MenuState> emit,
  ) async {
    try {
      await _menuRepository.updateProduct(event.product);
    } catch (e) {
      emit(MenuError(e.toString()));
    }
  }

  Future<void> _onDeleteProduct(
    DeleteProduct event,
    Emitter<MenuState> emit,
  ) async {
    try {
      await _menuRepository.deleteProduct(event.productId);
    } catch (e) {
      emit(MenuError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _productsSubscription?.cancel();
    return super.close();
  }
}
