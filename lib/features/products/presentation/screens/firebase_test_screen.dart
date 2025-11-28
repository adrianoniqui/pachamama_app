import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/product.dart';
import '../../data/repositories/product_repository_impl.dart';

class FirebaseTestScreen extends StatefulWidget {
  const FirebaseTestScreen({super.key});

  @override
  State<FirebaseTestScreen> createState() => _FirebaseTestScreenState();
}

class _FirebaseTestScreenState extends State<FirebaseTestScreen> {
  final repository = ProductRepositoryImpl();
  String? _statusMessage;

  void _showStatus(String message) {
    setState(() {
      _statusMessage = message;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addTestProduct() async {
    try {
      final newProduct = Product(
        id: const Uuid().v4(),
        name: 'Producto Test ${DateTime.now().second}',
        description: 'Descripción de prueba creada desde la app',
        price: 25.50,
        category: 'Pruebas',
        imageUrl: 'https://via.placeholder.com/150',
        isAvailable: true,
        stock: 10,
      );

      await repository.createProduct(newProduct);
      _showStatus('Producto creado: ${newProduct.name}');
      setState(() {}); // Recargar la lista (si no usamos stream)
    } catch (e) {
      _showStatus('Error al crear: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prueba de Firebase')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  _statusMessage ?? 'Presiona el botón para probar',
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _addTestProduct,
                  icon: const Icon(Icons.add),
                  label: const Text('Crear Producto de Prueba'),
                ),
              ],
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              'Lista de Productos (Firestore):',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: repository.getProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }
                final products = snapshot.data ?? [];
                if (products.isEmpty) {
                  return const Center(child: Text('No hay productos aún.'));
                }
                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ListTile(
                      title: Text(product.name),
                      subtitle: Text('\$${product.price} - ${product.id}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await repository.deleteProduct(product.id);
                          _showStatus('Producto eliminado');
                          setState(() {});
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
