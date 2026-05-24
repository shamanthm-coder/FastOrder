import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import '../core/notifications/app_notifications.dart';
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

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await AppNotifications.instance.init();
  final menuController = OwnerMenuController(
    const LocalMenuDatasource().getMenu(),
  );
  final ordersController = OrdersController();
  final billsController = BillsController();
  final customerTableController = CustomerTableController();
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
              child: const FastOrderApp(),
            ),
          ),
        ),
      ),
    ),
  );
}
