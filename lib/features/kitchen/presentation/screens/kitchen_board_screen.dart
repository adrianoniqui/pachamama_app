import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class KitchenBoardScreen extends StatelessWidget {
  const KitchenBoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cocina - Pedidos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/roles'),
        ),
      ),
      body: Row(
        children: [
          _KanbanColumn(
            title: 'PENDIENTE',
            color: Colors.redAccent,
            orders: const [
              {
                'id': '101',
                'table': 'Mesa 1',
                'items': ['Chicharrón Personal', 'Chicha Morada']
              },
              {
                'id': '104',
                'table': 'Mesa 5',
                'items': ['Chicharrón Familiar']
              },
            ],
          ),
          _KanbanColumn(
            title: 'EN PREPARACIÓN',
            color: Colors.orangeAccent,
            orders: const [
              {
                'id': '102',
                'table': 'Mesa 3',
                'items': ['Jalea Mixta']
              },
            ],
          ),
          _KanbanColumn(
            title: 'LISTO',
            color: Colors.greenAccent,
            orders: const [
              {
                'id': '100',
                'table': 'Mesa 2',
                'items': ['Leche de Tigre']
              },
            ],
          ),
        ],
      ),
    );
  }
}

class _KanbanColumn extends StatelessWidget {
  final String title;
  final Color color;
  final List<Map<String, dynamic>> orders;

  const _KanbanColumn({
    required this.title,
    required this.color,
    required this.orders,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.spaceCadet,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.circle, size: 12, color: color),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${orders.length}',
                      style: const TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '#${order['id']}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white54),
                              ),
                              Text(
                                order['table'],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.jordyBlue),
                              ),
                            ],
                          ),
                          const Divider(),
                          ...List<String>.from(order['items'])
                              .map((item) => Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 2),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.restaurant,
                                            size: 12, color: Colors.white30),
                                        const SizedBox(width: 8),
                                        Text(item),
                                      ],
                                    ),
                                  )),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {},
                                child: Text('MOVER >',
                                    style: TextStyle(color: color)),
                              ),
                            ],
                          ),
                        ],
                      ),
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
}
