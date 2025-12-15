import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

// Orders
import 'package:pachamama_pos/features/orders/data/repositories/firebase_order_repository.dart';
import 'package:pachamama_pos/features/orders/domain/repositories/order_repository.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/create_order.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/update_order.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/get_order_by_id.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/delete_order.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/get_orders_by_table.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/get_orders_by_status.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/get_active_orders.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/watch_active_orders.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/update_order_status.dart';
import 'package:pachamama_pos/features/orders/presentation/bloc/order_bloc.dart';

// Tables
import 'package:pachamama_pos/features/tables/data/repositories/firebase_table_repository.dart';
import 'package:pachamama_pos/features/tables/domain/repositories/table_repository.dart';
import 'package:pachamama_pos/features/tables/domain/usecases/watch_all_tables.dart';
import 'package:pachamama_pos/features/tables/domain/usecases/update_table_status.dart';
import 'package:pachamama_pos/features/tables/domain/usecases/initialize_tables.dart';
import 'package:pachamama_pos/features/tables/presentation/bloc/table_bloc.dart';

// Products
import 'package:pachamama_pos/features/products/data/repositories/product_repository_impl.dart';
import 'package:pachamama_pos/features/products/domain/repositories/product_repository.dart';
import 'package:pachamama_pos/features/products/domain/usecases/get_products.dart';
import 'package:pachamama_pos/features/products/presentation/bloc/product_bloc.dart';

// Printer
import 'package:pachamama_pos/features/printer/domain/repositories/printer_repository.dart';
import 'package:pachamama_pos/features/printer/data/repositories/bluetooth_printer_repository.dart';

final getIt = GetIt.instance;

/// Configura todas las dependencias del proyecto
/// Usa GetIt para inyección de dependencias (Dependency Injection)
Future<void> setupDependencies() async {
  // ═══════════════════════════════════════════════════════════
  // FIREBASE
  // ═══════════════════════════════════════════════════════════
  getIt.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  // ═══════════════════════════════════════════════════════════
  // REPOSITORIES
  // ═══════════════════════════════════════════════════════════

  // Orders Repository
  getIt.registerLazySingleton<OrderRepository>(
    () => FirebaseOrderRepository(firestore: getIt()),
  );

  // Tables Repository
  getIt.registerLazySingleton<TableRepository>(
    () => FirebaseTableRepository(getIt()),
  );

  // Products Repository
  getIt.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(firestore: getIt()),
  );

  // Printer Repository
  getIt.registerLazySingleton<PrinterRepository>(
    () => BluetoothPrinterRepository(),
  );

  // ═══════════════════════════════════════════════════════════
  // USE CASES - ORDERS
  // ═══════════════════════════════════════════════════════════

  getIt.registerLazySingleton(
    () => CreateOrder(getIt(), getIt()), // Repository + Printer
  );
  getIt.registerLazySingleton(() => UpdateOrder(getIt()));
  getIt.registerLazySingleton(() => GetOrderById(getIt()));
  getIt.registerLazySingleton(() => DeleteOrder(getIt()));
  getIt.registerLazySingleton(() => GetOrdersByTable(getIt()));
  getIt.registerLazySingleton(() => GetOrdersByStatus(getIt()));
  getIt.registerLazySingleton(() => GetActiveOrders(getIt()));
  getIt.registerLazySingleton(
    () => WatchActiveOrders(getIt()),
  ); // ← NUEVO: Stream
  getIt.registerLazySingleton(() => UpdateOrderStatus(getIt()));

  // ═══════════════════════════════════════════════════════════
  // USE CASES - TABLES
  // ═══════════════════════════════════════════════════════════

  getIt.registerLazySingleton(() => WatchAllTables(getIt()));
  getIt.registerLazySingleton(() => UpdateTableStatus(getIt()));
  getIt.registerLazySingleton(() => InitializeTables(getIt()));

  // ═══════════════════════════════════════════════════════════
  // USE CASES - PRODUCTS
  // ═══════════════════════════════════════════════════════════

  getIt.registerLazySingleton(() => GetProducts(getIt()));

  // ═══════════════════════════════════════════════════════════
  // BLOCS
  // ═══════════════════════════════════════════════════════════

  // OrderBloc - Factory porque puede haber múltiples instancias
  getIt.registerFactory(
    () => OrderBloc(
      createOrder: getIt(),
      updateOrder: getIt(),
      getOrderById: getIt(),
      deleteOrder: getIt(),
      getOrdersByTable: getIt(),
      getOrdersByStatus: getIt(),
      getActiveOrders: getIt(),
      watchActiveOrders: getIt(), // ← NUEVO
      updateOrderStatus: getIt(),
    ),
  );

  // TableBloc - Factory porque puede haber múltiples instancias
  getIt.registerFactory(
    () => TableBloc(
      watchAllTables: getIt(),
      updateTableStatus: getIt(),
      initializeTables: getIt(),
    ),
  );

  // ProductBloc - Factory para múltiples instancias
  getIt.registerFactory(() => ProductBloc(getProducts: getIt()));
}
