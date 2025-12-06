import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin General'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/roles'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time Filters (Visual only for now)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _TimeFilterButton(label: 'Día', isSelected: false),
                const SizedBox(width: 8),
                _TimeFilterButton(label: 'Semana', isSelected: false),
                const SizedBox(width: 8),
                _TimeFilterButton(label: 'Mes', isSelected: true),
              ],
            ),
            const SizedBox(height: 24),

            // Summary Cards
            const Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'Total Ventas',
                    value: 'S/ 12,450',
                    color: Colors.green,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _SummaryCard(
                    title: 'Utilidad Neta',
                    value: 'S/ 4,200',
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Sales Chart
            Text(
              'Tendencia de Ventas',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Container(
              height: 200,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.spaceCadet,
                borderRadius: BorderRadius.circular(16),
              ),
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 3),
                        FlSpot(1, 1),
                        FlSpot(2, 4),
                        FlSpot(3, 2),
                        FlSpot(4, 5),
                      ],
                      isCurved: true,
                      color: AppTheme.jordyBlue,
                      barWidth: 4,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.jordyBlue.withOpacity(0.2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Control Total Section
            Text(
              'Control Total del Sistema',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: AppTheme.lavender),
            ),
            const SizedBox(height: 16),
            _MenuButton(
              title: 'Inventario',
              subtitle: 'Gestionar stock e insumos',
              icon: Icons.inventory_2,
              onTap: () => context.push('/admin-inventory'),
            ),
            const SizedBox(height: 12),
            _MenuButton(
              title: 'Gestión de Menú',
              subtitle: 'Editar precios y productos',
              icon: Icons.restaurant_menu,
              onTap: () => context.push('/admin-menu'),
            ),
            const SizedBox(height: 12),
            _MenuButton(
              title: 'Métodos de Pago',
              subtitle: 'Configurar Yape/Plin/Efectivo',
              icon: Icons.payment,
              onTap: () {}, // Placeholder
            ),
            const SizedBox(height: 12),
            _MenuButton(
              title: 'Configurar Impresora',
              subtitle: 'Conectar impresora Bluetooth',
              icon: Icons.print,
              onTap: () => context.push('/printer-settings'),
            ),
            const SizedBox(height: 32),

            // Export Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // TODO: Implement PDF Export
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Generando Reporte PDF...')),
                  );
                },
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('EXPORTAR REPORTE DEL MES'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _TimeFilterButton extends StatelessWidget {
  final String label;
  final bool isSelected;

  const _TimeFilterButton({required this.label, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.jordyBlue : AppTheme.spaceCadet,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppTheme.oxfordBlue : Colors.white70,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.spaceCadet,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      tileColor: AppTheme.spaceCadet,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.oxfordBlue,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppTheme.jordyBlue),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
    );
  }
}
