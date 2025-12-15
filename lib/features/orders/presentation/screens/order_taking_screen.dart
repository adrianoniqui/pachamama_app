import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/domain/entities/product.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../tables/domain/entities/table_entity.dart';
import '../../../tables/domain/repositories/table_repository.dart';
import '../../../printer/domain/repositories/printer_repository.dart';
import '../../../products/presentation/bloc/product_bloc.dart';
import '../../../products/presentation/bloc/product_event.dart';
import '../../../products/presentation/bloc/product_state.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/order_item.dart';
import '../bloc/order_bloc.dart';
import '../bloc/order_event.dart';
import '../bloc/order_state.dart';
import '../widgets/order_confirmation_dialog.dart';

/// Pantalla mejorada para tomar pedidos
/// Diseño mobile-first con productos en grid + carrito inferior
class OrderTakingScreen extends StatefulWidget {
  final int tableId;
  final String? existingOrderId; // ID de orden existente (si mesa ocupada)

  const OrderTakingScreen({
    super.key,
    required this.tableId,
    this.existingOrderId,
  });

  @override
  State<OrderTakingScreen> createState() => _OrderTakingScreenState();
}

class _OrderTakingScreenState extends State<OrderTakingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _categories = ['Chicharrones', 'Bebidas', 'Extras'];

  // Carrito de compras (productId -> cantidad)
  final Map<String, CartItem> _cart = {};

  // ID de la orden (null si es nueva, tiene valor si es existente)
  String? _currentOrderId;
  bool _isLoadingOrder = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);

    // Si se proporcionó una orden existente, cargarla
    if (widget.existingOrderId != null) {
      _loadExistingOrder(widget.existingOrderId!);
    }
  }

  /// Carga una orden existente y pre-llena el carrito
  Future<void> _loadExistingOrder(String orderId) async {
    setState(() => _isLoadingOrder = true);

    try {
      context.read<OrderBloc>().add(LoadOrderByIdEvent(orderId));
      _currentOrderId = orderId;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar orden: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoadingOrder = false);
    }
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
    return BlocProvider<ProductBloc>(
      create: (context) => getIt<ProductBloc>()..add(const LoadProductsEvent()),
      child: BlocListener<OrderBloc, OrderState>(
        listener: (context, state) {
          // Cuando se carga una orden existente, pre-llenar el carrito
          if (state is OrderLoaded && _cart.isEmpty) {
            setState(() {
              for (final item in state.order.items) {
                _cart[item.productId] = CartItem(
                  id: item.productId,
                  name: item.name,
                  price: item.price,
                  quantity: item.quantity,
                );
              }
            });
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Text('Mesa ${widget.tableId}'),
                if (_isLoadingOrder) ...[
                  const SizedBox(width: 12),
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ],
              ],
            ),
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
                  existingOrderId: _currentOrderId,
                ),
              ),
            ],
          ),
        ),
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
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ProductError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Error: ${state.message}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<ProductBloc>().add(const LoadProductsEvent());
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (state is ProductsLoaded) {
          // Filtrar productos por categoría
          final products = state.products
              .where((p) => p.category == category && p.isAvailable)
              .toList();

          if (products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[600]),
                  const SizedBox(height: 16),
                  Text(
                    'No hay productos en "$category"',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            );
          }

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

        // Estado inicial
        return const Center(child: Text('Cargando productos...'));
      },
    );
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
  final String? existingOrderId; // ID de orden existente (si se está editando)

  const _CartBottomBar({
    required this.cart,
    required this.total,
    required this.tableId,
    this.existingOrderId,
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

  Future<void> _enviarACocina(BuildContext context) async {
    // 1. Mostrar diálogo de confirmación
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => OrderConfirmationDialog(
        cart: cart,
        total: total,
        tableNumber: tableId,
      ),
    );

    // 2. Si el usuario cancela, no hacer nada
    if (confirmed != true) return;

    // 3. Crear items de la orden
    final orderItems = cart.values.map((item) {
      return OrderItem(
        productId: item.id,
        name: item.name,
        quantity: item.quantity,
        price: item.price,
      );
    }).toList();

    // 4. Si hay una orden existente, ACTUALIZAR. Si no, CREAR
    if (existingOrderId != null) {
      // ACTUALIZAR orden existente
      final order = OrderEntity(
        id: existingOrderId!,
        tableNumber: tableId.toString(),
        status: 'pending',
        items: orderItems,
        subtotal: total,
        total: total,
        paymentMethod: '',
        createdBy: 'mesero_demo',
        createdAt: DateTime.now(), // Mantener original en producción
        updatedAt: DateTime.now(),
      );

      context.read<OrderBloc>().add(UpdateOrderEvent(order));

      // IMPRIMIR ticket actualizado
      await _printOrder(order);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Orden actualizada ✓'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } else {
      // CREAR nueva orden
      final orderId = const Uuid().v4();
      final order = OrderEntity(
        id: orderId,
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

      // Crear orden en Firebase
      context.read<OrderBloc>().add(CreateOrderEvent(order));

      // Actualizar estado de la mesa a "ocupada"
      // Usamos el repositorio directamente para actualizar
      // El Stream detectará el cambio automáticamente
      try {
        // Primero obtener la mesa por su número para tener el ID correcto
        final tableRepository = getIt<TableRepository>();
        final table = await tableRepository.getTableByNumber(tableId);

        if (table != null) {
          await tableRepository.updateTableStatus(
            table.id, // ← ID correcto del documento Firebase
            TableStatus.occupied,
            orderId,
          );
        }
      } catch (e) {
        // Si falla, mostrar error pero no bloquear la creación de la orden
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Orden creada, pero error al actualizar mesa: $e'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    }
  }

  /// Imprime el ticket de la orden
  Future<void> _printOrder(OrderEntity order) async {
    try {
      final printerRepository = getIt<PrinterRepository>();
      final isConnected = await printerRepository.isConnected();

      if (isConnected) {
        await printerRepository.printTicket(order);
      } else {
        print('Impresora no conectada - ticket no impreso');
      }
    } catch (e) {
      // Si falla la impresión, no bloquear el flujo
      print('Error al imprimir: $e');
    }
  }
}

// Modelos auxiliares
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
