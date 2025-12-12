import 'package\:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../tables/domain/entities/table_entity.dart';
import '../../../tables/presentation/bloc/table_bloc.dart';
import '../../../tables/presentation/bloc/table_event.dart';
import '../../../tables/presentation/bloc/table_state.dart';

///Pantalla de selección de mesas con sincronización en tiempo real
/// Las mesas se actualizan automáticamente cuando cambian en Firebase
class TablesScreen extends StatelessWidget {
  const TablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Crear instancia del TableBloc desde GetIt
      create: (_) => getIt<TableBloc>()..add(const WatchTablesEvent()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Selección de Mesa'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/roles'),
          ),
          actions: [
            // Botón para inicializar mesas (solo primera vez)
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: 'Inicializar mesas',
              onPressed: () {
                _showInitializeDialog(context);
              },
            ),
          ],
        ),
        body: BlocBuilder<TableBloc, TableState>(
          builder: (context, state) {
            if (state is TableLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppTheme.jordyBlue),
              );
            }

            if (state is TableError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: const TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<TableBloc>().add(const WatchTablesEvent());
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              );
            }

            if (state is TablesLoaded) {
              final tables = state.tables;

              if (tables.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.table_bar,
                        size: 80,
                        color: Colors.white24,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No hay mesas configuradas',
                        style: TextStyle(fontSize: 18, color: Colors.white54),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          _showInitializeDialog(context);
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Inicializar Mesas'),
                      ),
                    ],
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: tables.length,
                  itemBuilder: (context, index) {
                    final table = tables[index];
                    return _TableCard(
                      table: table,
                      onTap: () {
                        // Si la mesa está ocupada, pasar el orderId para editar
                        final queryParams = table.currentOrderId != null
                            ? '?orderId=${table.currentOrderId}'
                            : '';
                        context.push(
                          '/orders/take/${table.number}$queryParams',
                        );
                      },
                    );
                  },
                ),
              );
            }

            return const Center(child: Text('Cargando mesas...'));
          },
        ),
      ),
    );
  }

  void _showInitializeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Inicializar Mesas'),
        content: const Text(
          '¿Cuántas mesas deseas crear? (Se crearán solo si no existen)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TableBloc>().add(const InitializeTablesEvent(12));
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Inicializando 12 mesas...')),
              );
            },
            child: const Text('Crear 12 Mesas'),
          ),
        ],
      ),
    );
  }
}

/// Card deuna mesa individual
/// Muestra el estado en tiempo real (disponible/ocupada/reservada)
class _TableCard extends StatelessWidget {
  final TableEntity table;
  final VoidCallback onTap;

  const _TableCard({required this.table, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Determinar color y texto según el estado
    Color color;
    String statusText;
    IconData icon;

    switch (table.status) {
      case TableStatus.available:
        color = Colors.greenAccent;
        statusText = 'Libre';
        icon = Icons.check_circle;
        break;
      case TableStatus.occupied:
        color = Colors.redAccent;
        statusText = 'Ocupado';
        icon = Icons.local_dining;
        break;
      case TableStatus.reserved:
        color = Colors.orangeAccent;
        statusText = 'Reservado';
        icon = Icons.bookmark;
        break;
    }

    return Card(
      color: AppTheme.spaceCadet,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withOpacity(0.5), width: 2),
      ),
      child: InkWell(
        // Permitir click en mesas disponibles Y ocupadas
        // Solo deshabilitar mesas reservadas
        onTap: table.status != TableStatus.reserved ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.table_bar, size: 40, color: color),
            const SizedBox(height: 8),
            Text(
              'Mesa ${table.number}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 14, color: color),
                  const SizedBox(width: 4),
                  Text(
                    statusText,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
