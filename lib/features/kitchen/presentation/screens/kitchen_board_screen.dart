import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../orders/presentation/bloc/order_bloc.dart';
import '../../../orders/presentation/bloc/order_event.dart';
import '../../../orders/presentation/bloc/order_state.dart';
import '../../../orders/domain/entities/order_entity.dart';

/// Pantalla de cocina rediseñada - Mobile first
/// Tabs horizontales: PENDIENTE | LISTO
class KitchenBoardScreen extends StatefulWidget {
  const KitchenBoardScreen({super.key});

  @override
  State<KitchenBoardScreen> createState() => _KitchenBoardScreenState();
}

class _KitchenBoardScreenState extends State<KitchenBoardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Cargar órdenes activas al iniciar
    context.read<OrderBloc>().add(const LoadActiveOrdersEvent());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cocina - Pedidos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/roles'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<OrderBloc>().add(const LoadActiveOrdersEvent());
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.jordyBlue,
          labelColor: Colors.redAccent,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(icon: Icon(Icons.pending_actions), text: 'PENDIENTE'),
            Tab(icon: Icon(Icons.check_circle), text: 'LISTO'),
          ],
        ),
      ),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          if (state is OrderLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is OrderError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<OrderBloc>().add(
                        const LoadActiveOrdersEvent(),
                      );
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (state is OrdersListLoaded) {
            final pendingOrders = state.orders
                .where((order) => order.status == 'pending')
                .toList();
            final readyOrders = state.orders
                .where((order) => order.status == 'ready')
                .toList();

            return TabBarView(
              controller: _tabController,
              children: [
                _OrdersList(
                  orders: pendingOrders,
                  status: 'pending',
                  emptyMessage: 'No hay pedidos pendientes',
                ),
                _OrdersList(
                  orders: readyOrders,
                  status: 'ready',
                  emptyMessage: 'No hay pedidos listos',
                ),
              ],
            );
          }

          return const Center(child: Text('Cargando órdenes...'));
        },
      ),
    );
  }
}

/// Lista de órdenes por estado
class _OrdersList extends StatelessWidget {
  final List<OrderEntity> orders;
  final String status;
  final String emptyMessage;

  const _OrdersList({
    required this.orders,
    required this.status,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              status == 'pending' ? Icons.inbox : Icons.check_circle_outline,
              size: 80,
              color: Colors.white24,
            ),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: const TextStyle(color: Colors.white54, fontSize: 18),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _OrderCard(order: order);
      },
    );
  }
}

/// Card de orden individual
class _OrderCard extends StatelessWidget {
  final OrderEntity order;

  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final isPending = order.status == 'pending';
    final statusColor = isPending ? Colors.redAccent : Colors.greenAccent;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Orden # y Mesa
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.receipt, color: statusColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '#${order.id.substring(0, 8)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.jordyBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Mesa ${order.tableNumber}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Items del pedido
            ...order.items.map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '${item.quantity}x',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    if (item.notes != null && item.notes!.isNotEmpty)
                      const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: Colors.orange,
                      ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 16),

            // Timestamp
            Row(
              children: [
                const Icon(Icons.access_time, size: 14, color: Colors.white38),
                const SizedBox(width: 4),
                Text(
                  _formatTime(order.createdAt),
                  style: const TextStyle(fontSize: 12, color: Colors.white38),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Botón de acción
            if (isPending)
              SizedBox(
                width: double.infinity,
                child: BlocConsumer<OrderBloc, OrderState>(
                  listener: (context, state) {
                    if (state is OrderOperationSuccess) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(state.message)));
                      // Recargar lista
                      context.read<OrderBloc>().add(
                        const LoadActiveOrdersEvent(),
                      );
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
                      onPressed: state is OrderLoading
                          ? null
                          : () {
                              context.read<OrderBloc>().add(
                                UpdateOrderStatusEvent(order.id, 'ready'),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: state is OrderLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                          : const Icon(Icons.check_circle),
                      label: const Text(
                        'MARCAR COMO LISTO',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Ahora';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} min';
    } else {
      return 'Hace ${difference.inHours}h ${difference.inMinutes % 60}m';
    }
  }
}
