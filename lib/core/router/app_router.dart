import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/home/presentation/screens/role_selection_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/inventory_screen.dart';
import '../../features/admin/presentation/screens/menu_management_screen.dart';
import '../../features/orders/presentation/screens/tables_screen.dart';
import '../../features/orders/presentation/screens/order_taking_screen.dart';
import '../../features/kitchen/presentation/screens/kitchen_board_screen.dart';
import '../../features/products/presentation/screens/firebase_test_screen.dart';
import '../../features/printer/presentation/screens/printer_settings_screen.dart';

// Placeholders for screens not yet created to avoid import errors if file doesn't exist yet
// We will create these files in the next steps, but for now let's assume they exist or use placeholders if imports fail.
// Actually, to be safe and avoid compilation errors before I create the files, I will use placeholders HERE if I haven't created the files yet.
// But I am about to create them. So I will define the routes but maybe comment out the imports until I create the files?
// No, I'll create the files immediately after this.

final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/test-firebase',
      builder: (context, state) => const FirebaseTestScreen(),
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/roles',
      builder: (context, state) => const RoleSelectionScreen(),
    ),
    GoRoute(
      path: '/admin-general',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/admin-inventory',
      builder: (context, state) => const InventoryScreen(),
    ),
    GoRoute(
      path: '/admin-menu',
      builder: (context, state) => const MenuManagementScreen(),
    ),
    // Placeholders
    GoRoute(path: '/orders', builder: (context, state) => const TablesScreen()),
    GoRoute(
      path: '/orders/take/:tableId',
      builder: (context, state) {
        final tableId = int.parse(state.pathParameters['tableId']!);
        final existingOrderId = state.uri.queryParameters['orderId'];
        return OrderTakingScreen(
          tableId: tableId,
          existingOrderId: existingOrderId,
        );
      },
    ),
    GoRoute(
      path: '/kitchen',
      builder: (context, state) => const KitchenBoardScreen(),
    ),
    GoRoute(
      path: '/admin-daily',
      builder: (context, state) =>
          const Scaffold(body: Center(child: Text('Admin Daily Screen'))),
    ),
    GoRoute(
      path: '/printer-settings',
      builder: (context, state) => const PrinterSettingsScreen(),
    ),
  ],
);
