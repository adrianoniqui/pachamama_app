import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pedido - Mesa ${widget.tableId}'),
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
      body: Row(
        children: [
          // Product Grid (Left 60%)
          Expanded(
            flex: 3,
            child: TabBarView(
              controller: _tabController,
              children: _categories.map((category) {
                return _ProductGrid(category: category);
              }).toList(),
            ),
          ),
          // Cart Summary (Right 40%)
          Expanded(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.spaceCadet,
                border: Border(
                    left: BorderSide(color: Colors.white.withOpacity(0.1))),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Resumen del Pedido',
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: 3, // Mock cart items
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text('Item Pedido #${index + 1}'),
                          subtitle: const Text('S/ 15.00'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () {}),
                              const Text('1'),
                              IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () {}),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total:',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('S/ 45.00',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.jordyBlue)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  // Send to Kitchen
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text('Enviado a Cocina')));
                                  context.pop();
                                },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange),
                                child: const Text('COCINA'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  // Pay
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text('Procesando Pago...')));
                                },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green),
                                child: const Text('COBRAR'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  final String category;

  const _ProductGrid({required this.category});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              // Add to cart
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    color: Colors.grey[800],
                    child: const Icon(Icons.fastfood,
                        size: 40, color: Colors.white24),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$category #$index',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const Text('S/ 20.00',
                          style: TextStyle(color: AppTheme.jordyBlue)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
