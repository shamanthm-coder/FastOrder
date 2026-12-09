import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/di/app_dependencies.dart';
import '../core/routing/table_deep_link.dart';
import '../core/notifications/app_notifications.dart';
import '../core/supabase/supabase_service.dart';
import '../features/bill/presentation/state/bills_controller.dart';
import '../features/bill/presentation/state/bills_scope.dart';
import '../features/cart/presentation/state/cart_controller.dart';
import '../features/cart/presentation/state/cart_scope.dart';
import '../features/customer/presentation/state/customer_table_controller.dart';
import '../features/customer/presentation/state/customer_table_scope.dart';
import '../features/menu/data/datasources/local_menu_datasource.dart';
import '../features/orders/presentation/state/orders_controller.dart';
import '../features/orders/presentation/state/orders_scope.dart';
import '../features/owner/presentation/state/owner_menu_controller.dart';
import '../features/owner/presentation/state/owner_menu_scope.dart';
import 'app.dart';

/// Firebase is only configured for Android (google-services.json). Web has no
/// FirebaseOptions and iOS has no GoogleService-Info.plist, so initializeApp()
/// throws there; nothing reads from Firebase yet, so don't block start-up.
Future<void> _initFirebase() async {
  try {
    await Firebase.initializeApp();
  } catch (error) {
    debugPrint('[Firebase] init skipped: $error');
  }
}

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final localCatalog = const LocalMenuDatasource().getMenu();

  await Future.wait([
    _initFirebase(),
    SupabaseService.instance.initialize(),
    AppNotifications.instance.init(),
  ]);

  final deps = await AppDependencies.create();

  // Show UI immediately with embedded menu; sync Supabase in background.
  unawaited(
    deps.menuSeedService.seedIfEmpty().catchError((Object error, StackTrace stack) {
      debugPrint('[MenuSeed] failed: $error\n$stack');
    }),
  );

  final menuController = OwnerMenuController(
    deps.menuRepository,
    initialCatalog: localCatalog,
  );
  final ordersController = OrdersController(deps.orderRepository);
  final billsController = BillsController(deps.billRepository);
  final customerTableController = CustomerTableController();

  final initialTable = kIsWeb ? TableDeepLink.parseTable(Uri.base) : null;
  if (initialTable != null) {
    customerTableController.selectTable(initialTable);
  }

  runApp(
    OwnerMenuScope(
      controller: menuController,
      child: OrdersScope(
        controller: ordersController,
        child: BillsScope(
          controller: billsController,
          child: CustomerTableScope(
            controller: customerTableController,
            child: CartScope(
              controller: CartController(),
              child: FastOrderApp(initialTable: initialTable),
            ),
          ),
        ),
      ),
    ),
  );
}
