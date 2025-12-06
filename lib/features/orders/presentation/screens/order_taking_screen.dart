import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/order_item.dart';
import '../bloc/order_bloc.dart';
import '../bloc/order_event.dart';
import '../bloc/order_state.dart';

/// Pantalla mejorada para tomar pedidos
/// Diseño mobile-first con productos en grid + carrito inferior
class OrderTakingScreen extends StatefulWidget {
  final int tableId;

  const OrderTakingScreen({super.key, required this.tableId});

  @override
  State<OrderTakingScreen> createState() => _OrderTakingScreenState();
}

class _OrderTakingScreenState extends State<OrderTakingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _categories = ['Chicharrones', 'Bebidas', 'Extras'];

  // Carrito de compras (productId -> cantidad)
  final Map<String, CartItem> _cart = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Agregar producto al carrito
  void _addToCart(String id, String name, double price) {
    setState(() {
      if (_cart.containsKey(id)) {
        _cart[id]!.quantity++;
      } else {
        _cart[id] = CartItem(id: id, name: name, price: price, quantity: 1);
      }
    });
  }

  // Quitar del carrito
  void _removeFromCart(String id) {
    setState(() {
      if (_cart.containsKey(id)) {
        if (_cart[id]!.quantity > 1) {
          _cart[id]!.quantity--;
        } else {
          _cart.remove(id);
        }
      }
    });
  }

  // Calcular total
  double get _total {
    return _cart.values.fold(
      0.0,
      (sum, item) => sum + (item.price * item.quantity),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mesa ${widget.tableId}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.jordyBlue,
          labelColor: AppTheme.jordyBlue,
          unselectedLabelColor: Colors.white54,
          tabs: _categories.map((c) => Tab(text: c)).toList(),
        ),
      ),
      body: Column(
        children: [
          // Grid de productos (ocupa la mayor parte)
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _categories.map((category) {
                return _ProductGrid(
                  category: category,
                  cart: _cart,
                  onAdd: _addToCart,
                  onRemove: _removeFromCart,
                );
              }).toList(),
            ),
          ),

          // Carrito y botones (parte inferior)
          SafeArea(
            child: _CartBottomBar(
              cart: _cart,
              total: _total,
              tableId: widget.tableId,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget del grid de productos
class _ProductGrid extends StatelessWidget {
  final String category;
  final Map<String, CartItem> cart;
  final Function(String, String, double) onAdd;
  final Function(String) onRemove;

  const _ProductGrid({
    required this.category,
    required this.cart,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    // Productos demo por categoría
    final products = _getProductsByCategory(category);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final quantity = cart[product.id]?.quantity ?? 0;

        return _ProductCard(
          product: product,
          quantity: quantity,
          onAdd: () => onAdd(product.id, product.name, product.price),
          onRemove: () => onRemove(product.id),
        );
      },
    );
  }

  List<Product> _getProductsByCategory(String category) {
    // TODO: Conectar con Firebase para obtener productos reales
    if (category == 'Chicharrones') {
      return [
        Product(id: 'chich_1', name: 'Chicharrón Clásico', price: 20.0),
        Product(id: 'chich_2', name: 'Chicharrón Premium', price: 25.0),
        Product(id: 'chich_3', name: 'Chicharrón Picante', price: 22.0),
        Product(id: 'chich_4', name: 'Chicharrón Familiar', price: 35.0),
      ];
    } else if (category == 'Bebidas') {
      return [
        Product(id: 'beb_1', name: 'Inca Kola', price: 5.0),
        Product(id: 'beb_2', name: 'Coca Cola', price: 5.0),
        Product(id: 'beb_3', name: 'Chicha Morada', price: 6.0),
        Product(id: 'beb_4', name: 'Limonada', price: 4.0),
      ];
    } else {
      return [
        Product(id: 'ext_1', name: 'Papas Fritas', price: 8.0),
        Product(id: 'ext_2', name: 'Yuca Frita', price: 7.0),
        Product(id: 'ext_3', name: 'Ensalada', price: 10.0),
        Product(id: 'ext_4', name: 'Camote Frito', price: 6.0),
      ];
    }
  }
}

/// Card de producto individual (estilo similar a mesa)
class _ProductCard extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _ProductCard({
    required this.product,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Imagen del producto
          Expanded(
            flex: 3,
            child: Container(
              color: quantity > 0
                  ? AppTheme.jordyBlue.withOpacity(0.3)
                  : Colors.grey[800],
              child: const Icon(
                Icons.fastfood,
                size: 50,
                color: Colors.white54,
              ),
            ),
          ),

          // Info del producto
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'S/ ${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppTheme.jordyBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Botones +/- integrados
          Container(
            color: AppTheme.spaceCadet,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle),
                  color: quantity > 0 ? Colors.red : Colors.grey,
                  onPressed: quantity > 0 ? onRemove : null,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                Text(
                  quantity.toString(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: quantity > 0 ? AppTheme.jordyBlue : Colors.grey,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle),
                  color: AppTheme.jordyBlue,
                  onPressed: onAdd,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra inferior con carrito y botones
class _CartBottomBar extends StatelessWidget {
  final Map<String, CartItem> cart;
  final double total;
  final int tableId;

  const _CartBottomBar({
    required this.cart,
    required this.total,
    required this.tableId,
  });

  @override
  Widget build(BuildContext context) {
    final itemCount = cart.values.fold(0, (sum, item) => sum + item.quantity);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.spaceCadet,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Resumen
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$itemCount items', style: const TextStyle(fontSize: 16)),
              Text(
                'Total: S/ ${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.jordyBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Botones COCINA y COBRAR
          Row(
            children: [
              Expanded(
                child: BlocConsumer<OrderBloc, OrderState>(
                  listener: (context, state) {
                    if (state is OrderOperationSuccess) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(state.message)));
                      context.pop();
                    } else if (state is OrderError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.message),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    return ElevatedButton.icon(
                      onPressed: cart.isEmpty || state is OrderLoading
                          ? null
                          : () => _enviarACocina(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: state is OrderLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.restaurant),
                      label: const Text('COCINA'),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: cart.isEmpty
                      ? null
                      : () {
                          // TODO: Implementar cobrar directo
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Función COBRAR próximamente'),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.attach_money),
                  label: const Text('COBRAR'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _enviarACocina(BuildContext context) {
    // Crear orden con items del carrito
    final orderItems = cart.values.map((item) {
      return OrderItem(
        productId: item.id,
        name: item.name,
        quantity: item.quantity,
        price: item.price,
      );
    }).toList();

    final order = OrderEntity(
      id: const Uuid().v4(),
      tableNumber: tableId.toString(),
      status: 'pending',
      items: orderItems,
      subtotal: total,
      total: total,
      paymentMethod: '',
      createdBy: 'mesero_demo',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    context.read<OrderBloc>().add(CreateOrderEvent(order));
  }
}

// Modelos auxiliares
class Product {
  final String id;
  final String name;
  final double price;

  Product({required this.id, required this.name, required this.price});
}

class CartItem {
  final String id;
  final String name;
  final double price;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
  });
}
