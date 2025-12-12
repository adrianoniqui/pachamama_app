import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../screens/order_taking_screen.dart';

/// Diálogo de confirmación antes de enviar pedido a cocina
/// Muestra un resumen categorizado y permite confirmar o cancelar
class OrderConfirmationDialog extends StatelessWidget {
  final Map<String, CartItem> cart;
  final double total;
  final int tableNumber;

  const OrderConfirmationDialog({
    super.key,
    required this.cart,
    required this.total,
    required this.tableNumber,
  });

  @override
  Widget build(BuildContext context) {
    // Agrupar items por categoría según su ID
    final chicharrones = _filterByCategory('chich_');
    final bebidas = _filterByCategory('beb_');
    final extras = _filterByCategory('ext_');

    final itemCount = cart.values.fold(0, (sum, item) => sum + item.quantity);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ═══════════ HEADER ═══════════
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.jordyBlue.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.receipt_long,
                    color: AppTheme.jordyBlue,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Confirmar Pedido',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white54),
                  onPressed: () => Navigator.pop(context, false),
                ),
              ],
            ),

            const Divider(height: 24, color: Colors.white24),

            // ═══════════ INFORMACIÓN DE MESA ═══════════
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.yInMnBlue.withOpacity(0.3),
                    AppTheme.spaceCadet.withOpacity(0.3),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.jordyBlue.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.table_bar, color: AppTheme.jordyBlue),
                      const SizedBox(width: 8),
                      Text(
                        'Mesa $tableNumber',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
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
                      color: AppTheme.lavender.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$itemCount items',
                      style: const TextStyle(
                        color: AppTheme.lavender,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ═══════════ ITEMS AGRUPADOS POR CATEGORÍA ═══════════
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (chicharrones.isNotEmpty)
                      _buildCategorySection(
                        '🍖 Chicharrones',
                        chicharrones,
                        Colors.orange,
                      ),
                    if (bebidas.isNotEmpty)
                      _buildCategorySection('🥤 Bebidas', bebidas, Colors.blue),
                    if (extras.isNotEmpty)
                      _buildCategorySection('🍟 Extras', extras, Colors.green),
                  ],
                ),
              ),
            ),

            const Divider(height: 24, color: Colors.white24),

            // ═══════════ TOTAL ═══════════
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.oxfordBlue.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TOTAL',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    'S/ ${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.jordyBlue,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ═══════════ BOTONES ═══════════
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.white30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.close, color: Colors.white70),
                    label: const Text(
                      'Cancelar',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                    icon: const Icon(Icons.restaurant, color: Colors.white),
                    label: const Text(
                      'Enviar a Cocina',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Filtra items del carrito por categoría
  List<CartItem> _filterByCategory(String prefix) {
    return cart.values.where((item) => item.id.startsWith(prefix)).toList();
  }

  /// Construye una sección de categoría con sus items
  Widget _buildCategorySection(
    String title,
    List<CartItem> items,
    Color accentColor,
  ) {
    final categoryTotal = items.fold<double>(
      0.0,
      (sum, item) => sum + (item.price * item.quantity),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Título de categoría
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: accentColor,
              ),
            ),
            Text(
              'S/ ${categoryTotal.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: accentColor.withOpacity(0.8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Items de la categoría
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                // Cantidad
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: Text(
                      '${item.quantity}x',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Nombre del producto
                Expanded(
                  child: Text(
                    item.name,
                    style: const TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                ),

                // Precio total del item
                Text(
                  'S/ ${(item.price * item.quantity).toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }
}
