import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/repositories/firebase_menu_repository.dart';
import '../../domain/entities/product.dart';
import '../bloc/menu_bloc.dart';

class MenuManagementScreen extends StatelessWidget {
  const MenuManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          MenuBloc(menuRepository: FirebaseMenuRepository())
            ..add(LoadProducts()),
      child: const _MenuManagementView(),
    );
  }
}

class _MenuManagementView extends StatelessWidget {
  const _MenuManagementView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Menú'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocBuilder<MenuBloc, MenuState>(
        builder: (context, state) {
          if (state is MenuLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is MenuError) {
            return Center(child: Text('Error: ${state.message}'));
          } else if (state is MenuLoaded) {
            if (state.products.isEmpty) {
              return const Center(
                child: Text('No hay productos. ¡Agrega uno!'),
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: state.products.length,
              itemBuilder: (context, index) {
                final product = state.products[index];
                return _ProductCard(product: product);
              },
            );
          }
          return const Center(child: Text('Iniciando...'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductDialog(context),
        backgroundColor: AppTheme.jordyBlue,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showProductDialog(BuildContext context, {Product? product}) {
    final nameController = TextEditingController(text: product?.name ?? '');
    final priceController = TextEditingController(
      text: product?.price.toString() ?? '',
    );
    final categoryController = TextEditingController(
      text: product?.category ?? 'General',
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.spaceCadet,
        title: Text(product == null ? 'Nuevo Plato' : 'Editar Plato'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nombre'),
              style: const TextStyle(color: Colors.white),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Precio (S/)'),
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
            ),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(labelText: 'Categoría'),
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text;
              final price = double.tryParse(priceController.text) ?? 0.0;
              final category = categoryController.text;

              if (name.isNotEmpty && price > 0) {
                final newProduct = Product(
                  id:
                      product?.id ??
                      '', // ID vacío para nuevos, Firestore lo generará si usamos .add() pero aquí el repo maneja la lógica
                  name: name,
                  price: price,
                  category: category,
                  isAvailable: true,
                );

                if (product == null) {
                  context.read<MenuBloc>().add(AddProduct(newProduct));
                } else {
                  context.read<MenuBloc>().add(UpdateProduct(newProduct));
                }
                Navigator.pop(dialogContext);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.jordyBlue,
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              color: Colors.grey[800],
              child: product.imageUrl != null
                  ? Image.network(product.imageUrl!, fit: BoxFit.cover)
                  : const Icon(Icons.fastfood, size: 50, color: Colors.white54),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'S/ ${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppTheme.jordyBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () {
                        // Hacky way to access the _MenuManagementView methods or just rebuild the dialog logic here
                        // For simplicity, I'll just copy the dialog logic or make it static/public.
                        // Better: Pass a callback or use a proper mixin.
                        // For this "Junior Dev" lesson, let's just find the parent context's method? No, that's hard.
                        // Let's just re-implement the dialog call here or move it to a separate widget.
                        // I will move the dialog logic to a static method or just duplicate it for now to keep it simple in one file.
                        // Actually, I can't access _showProductDialog from here easily.
                        // I will make _showProductDialog a static method of _MenuManagementView or just put it in the file scope.
                        _showProductDialog(context, product);
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        size: 20,
                        color: Colors.redAccent,
                      ),
                      onPressed: () {
                        context.read<MenuBloc>().add(DeleteProduct(product.id));
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Helper function for dialog (moved out of class to be accessible)
void _showProductDialog(BuildContext context, [Product? product]) {
  final nameController = TextEditingController(text: product?.name ?? '');
  final priceController = TextEditingController(
    text: product?.price.toString() ?? '',
  );
  final categoryController = TextEditingController(
    text: product?.category ?? 'General',
  );

  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppTheme.spaceCadet,
      title: Text(product == null ? 'Nuevo Plato' : 'Editar Plato'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'Nombre'),
            style: const TextStyle(color: Colors.white),
          ),
          TextField(
            controller: priceController,
            decoration: const InputDecoration(labelText: 'Precio (S/)'),
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
          ),
          TextField(
            controller: categoryController,
            decoration: const InputDecoration(labelText: 'Categoría'),
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            final name = nameController.text;
            final price = double.tryParse(priceController.text) ?? 0.0;
            final category = categoryController.text;

            if (name.isNotEmpty && price > 0) {
              final newProduct = Product(
                id: product?.id ?? '',
                name: name,
                price: price,
                category: category,
                isAvailable: true,
              );

              if (product == null) {
                context.read<MenuBloc>().add(AddProduct(newProduct));
              } else {
                context.read<MenuBloc>().add(UpdateProduct(newProduct));
              }
              Navigator.pop(dialogContext);
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.jordyBlue),
          child: const Text('Guardar'),
        ),
      ],
    ),
  );
}
