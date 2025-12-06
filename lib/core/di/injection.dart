import 'package:get_it/get_it.dart';
import 'package:pachamama_pos/features/orders/data/repositories/firebase_order_repository.dart';
import 'package:pachamama_pos/features/orders/domain/repositories/order_repository.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/create_order.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/update_order.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/get_order_by_id.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/delete_order.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/get_orders_by_table.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/get_orders_by_status.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/get_active_orders.dart';
import 'package:pachamama_pos/features/orders/domain/usecases/update_order_status.dart';
import 'package:pachamama_pos/features/orders/presentation/bloc/order_bloc.dart';
import 'package:pachamama_pos/features/printer/domain/repositories/printer_repository.dart';
import 'package:pachamama_pos/features/printer/data/repositories/bluetooth_printer_repository.dart';

final getIt = GetIt.instance;

/// Configura todas las dependencias
Future<void> setupDependencies() async {
  // Repositories
  getIt.registerLazySingleton<OrderRepository>(() => FirebaseOrderRepository());
  getIt.registerLazySingleton<PrinterRepository>(
    () => BluetoothPrinterRepository(),
  );

  // Use Cases
  getIt.registerLazySingleton(
    () => CreateOrder(getIt(), getIt()),
  ); // Repository + Printer
  getIt.registerLazySingleton(() => UpdateOrder(getIt()));
  getIt.registerLazySingleton(() => GetOrderById(getIt()));
  getIt.registerLazySingleton(() => DeleteOrder(getIt()));
  getIt.registerLazySingleton(() => GetOrdersByTable(getIt()));
  getIt.registerLazySingleton(() => GetOrdersByStatus(getIt()));
  getIt.registerLazySingleton(() => GetActiveOrders(getIt()));
  getIt.registerLazySingleton(() => UpdateOrderStatus(getIt()));

  // BLoC
  getIt.registerFactory(
    () => OrderBloc(
      createOrder: getIt(),
      updateOrder: getIt(),
      getOrderById: getIt(),
      deleteOrder: getIt(),
      getOrdersByTable: getIt(),
      getOrdersByStatus: getIt(),
      getActiveOrders: getIt(),
      updateOrderStatus: getIt(),
    ),
  );
}
