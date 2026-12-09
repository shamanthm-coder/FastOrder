import 'package:fast_order/app/app.dart';
import 'package:fast_order/core/di/app_dependencies.dart';
import 'package:fast_order/features/bill/presentation/state/bills_controller.dart';
import 'package:fast_order/features/bill/presentation/state/bills_scope.dart';
import 'package:fast_order/features/cart/presentation/state/cart_controller.dart';
import 'package:fast_order/features/cart/presentation/state/cart_scope.dart';
import 'package:fast_order/features/customer/presentation/state/customer_table_controller.dart';
import 'package:fast_order/features/customer/presentation/state/customer_table_scope.dart';
import 'package:fast_order/features/menu/data/datasources/local_menu_datasource.dart';
import 'package:fast_order/features/orders/presentation/state/orders_controller.dart';
import 'package:fast_order/features/orders/presentation/state/orders_scope.dart';
import 'package:fast_order/features/owner/presentation/state/owner_menu_controller.dart';
import 'package:fast_order/features/owner/presentation/state/owner_menu_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Customer can order and switch to the Owner dashboard', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final catalog = const LocalMenuDatasource().getMenu();
    final dish = catalog.firstWhere(
      (item) => item.canOrder && item.isOrderableNow,
    );
    final deps = (await tester.runAsync(AppDependencies.create))!;
    final menu = OwnerMenuController(
      deps.menuRepository,
      initialCatalog: catalog,
    );
    final orders = OrdersController(deps.orderRepository);
    final bills = BillsController(deps.billRepository);
    final table = CustomerTableController();
    final cart = CartController();
    addTearDown(deps.dispose);
    addTearDown(menu.dispose);
    addTearDown(orders.dispose);
    addTearDown(bills.dispose);
    addTearDown(table.dispose);
    addTearDown(cart.dispose);

    await tester.pumpWidget(
      OwnerMenuScope(
        controller: menu,
        child: OrdersScope(
          controller: orders,
          child: BillsScope(
            controller: bills,
            child: CustomerTableScope(
              controller: table,
              child: CartScope(controller: cart, child: const FastOrderApp()),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Customer'));
    await tester.pumpAndSettle();
    expect(find.text('Order at your table'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    final continueButton = find.widgetWithText(
      FilledButton,
      'Continue to menu',
    );
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
    await tester.tap(find.text('04'));
    await tester.pump();
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    expect(table.tableNumber, 4);

    await tester.enterText(find.byType(TextField), dish.name);
    await tester.pumpAndSettle();
    final dishPhoto = find.byWidgetPredicate(
      (widget) => widget is Hero && widget.tag == 'food_${dish.id}',
    );
    await tester.ensureVisible(dishPhoto);
    await tester.tap(dishPhoto);
    await tester.pumpAndSettle();
    expect(find.text('Add to cart'), findsOneWidget);
    final increase = find.byTooltip('Increase quantity');
    await tester.ensureVisible(increase);
    await tester.tap(increase);
    await tester.tap(find.text('Add to cart'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(FilledButton, 'Add to cart').hitTestable(),
    );
    await tester.pumpAndSettle();
    expect(cart.totalItemCount, 2);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Subtotal'), findsOneWidget);
    expect(find.text('Place order'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bills and receipts'));
    await tester.pumpAndSettle();
    expect(find.text('Your bill'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch role'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Owner'));
    await tester.pumpAndSettle();
    expect(find.text('Owner dashboard'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'Owner dashboard layout');

    for (final (entry, heading) in [
      ('Menu & pricing', 'Menu & pricing'),
      ('Orders', 'Orders'),
      ('Pending bills', 'Pending bills'),
      ('Paid bills today', 'Paid today'),
    ]) {
      final action = find.text(entry);
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, heading), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$heading layout');
      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
