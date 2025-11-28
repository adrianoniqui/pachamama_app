# Roadmap del Proyecto Pachamama POS

Este documento define los objetivos secuenciales para completar la aplicación, asegurando un desarrollo ordenado y modular.

## Arquitectura y Lógica
Utilizamos **Clean Architecture** para separar las responsabilidades:
- **Presentation**: UI (Screens) y Lógica de Estado (Blocs).
- **Domain**: Reglas de negocio (Entities, Repositories Interfaces).
- **Data**: Implementación de repositorios y fuentes de datos (Firebase).

Cada paso abajo está diseñado para ser un "bloque" de trabajo manejable.

## Objetivos Secuenciales

### Fase 1: Gestión de Productos (El Corazón)
1.  [x] **Verificar Repositorio de Productos**: Asegurar que `ProductRepository` tenga métodos para Crear, Leer, Actualizar y Borrar (CRUD) productos en Firebase.
2.  [x] **Implementar ProductBloc**: Crear el BLoC que manejará el estado de los productos (Cargando, Lista de Productos, Error). (Implementado como `MenuBloc` en Admin).
3.  [x] **Conectar Pantalla de Menú**: Hacer que `MenuManagementScreen` use `ProductBloc` para mostrar los productos reales y permitir agregar/editar.

### Fase 2: Toma de Pedidos (Meseros)
4.  [ ] **Pantalla de Mesas**: Finalizar `TablesScreen` para visualizar y seleccionar mesas disponibles/ocupadas.
5.  [ ] **Lógica de Carrito/Orden**: Crear un `OrderBloc` que permita agregar productos a una orden temporal.
6.  [ ] **Pantalla de Toma de Pedidos**: Conectar `OrderTakingScreen` con `ProductBloc` (para ver productos) y `OrderBloc` (para construir el pedido).

### Fase 3: Procesamiento de Pedidos (Backend)
7.  [ ] **Modelo y Repositorio de Pedidos**: Crear `OrderModel` y `OrderRepository` para guardar las órdenes en Firebase.
8.  [ ] **Enviar a Cocina**: Implementar la acción de "Confirmar Pedido" que guarda la orden y la hace visible para la cocina.
9.  [ ] **Impresión de Voucher**: Integrar impresión térmica por Bluetooth para generar ticket con detalle y total al confirmar el pedido.

### Fase 4: Cocina (Display)
10. [ ] **KitchenBloc**: Crear un BLoC que escuche en tiempo real (Streams) las nuevas órdenes en Firebase.
11. [ ] **Tablero de Cocina**: Conectar `KitchenBoardScreen` a `KitchenBloc` para mostrar tickets de pedidos.
12. [ ] **Gestión de Estados**: Permitir cambiar el estado del pedido (Pendiente -> En Preparación -> Listo).

### Fase 5: Inventario y Administración
13. [ ] **Gestión de Inventario**: Conectar `InventoryScreen` para controlar el stock de productos.
14. [ ] **Descuento de Stock**: Lógica para restar inventario automáticamente al confirmar una orden.
15. [ ] **Cierre de Caja (Admin Diario)**: Implementar resumen de ventas del día.

### Fase 6: Pulido y UX Premium
16. [ ] **Revisión de Diseño**: Asegurar que todos los colores (Oxford Blue, Lavender, etc.) y tipografías coincidan con la visión "Premium".
17. [ ] **Animaciones**: Agregar micro-interacciones y transiciones suaves.
