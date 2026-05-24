import 'package:flutter/material.dart';

import '../core/notifications/app_notifications.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_mesh_background.dart';
import '../features/bill/domain/entities/bill_line.dart';
import '../features/bill/presentation/pages/bill_page.dart';
import '../features/bill/presentation/state/bills_scope.dart';
import '../features/cart/presentation/state/cart_controller.dart';
import '../features/cart/presentation/state/cart_scope.dart';
import '../features/cart/presentation/pages/cart_page.dart';
import '../features/customer/presentation/pages/customer_order_track_page.dart';
import '../features/customer/presentation/state/customer_table_scope.dart';
import '../features/menu/domain/entities/food_category.dart';
import '../features/menu/domain/entities/food_item.dart';
import '../features/menu/domain/entities/menu_section.dart';
import '../features/menu/presentation/pages/home_page.dart';
import '../features/menu/presentation/pages/product_details_page.dart';
import '../features/onboarding/presentation/pages/welcome_page.dart';
import '../features/orders/presentation/state/orders_scope.dart';
import '../features/owner/presentation/state/owner_menu_scope.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import 'bottom_bar.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int navIndex = 0;
  String selectedSection = MenuSection.all;
  String query = '';
  FoodCategory categoryFilter = FoodCategory.all;

  List<FoodItem> _filter(List<FoodItem> items) {
    final q = query.trim().toLowerCase();
    return items.where((it) {
      final sectionOk =
          selectedSection == MenuSection.all || it.menuSection == selectedSection;
      final categoryOk =
          categoryFilter == FoodCategory.all || it.category == categoryFilter;
      final qOk = q.isEmpty ||
          it.name.toLowerCase().contains(q) ||
          it.kannadaName.contains(q) ||
          it.menuSection.toLowerCase().contains(q);
      return sectionOk && categoryOk && qOk;
    }).toList();
  }

  List<BillLine> _cartLines(List<FoodItem> items, CartController cart) {
    final byId = {for (final it in items) it.id: it};
    return [
      for (final entry in cart.quantities.entries)
        if (byId[FoodItem.foodIdFromCartKey(entry.key)] != null)
          _billLineFor(
            cart,
            byId[FoodItem.foodIdFromCartKey(entry.key)]!,
            entry.key,
            entry.value,
          ),
    ];
  }

  BillLine _billLineFor(CartController cart, FoodItem item, String cartKey, int qty) {
    final variant = FoodItem.variantFromCartKey(cartKey);
    final option = item.optionForVariant(variant);
    if (option == null || !option.isOrderable) {
      return BillLine(id: cartKey, name: item.name, qty: qty, unitPrice: 0);
    }
    return BillLine(
      id: cartKey,
      name: item.lineNameFor(variant),
      qty: qty,
      unitPrice: option.amount!,
      customization: cart.customizationFor(cartKey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);
    final menu = OwnerMenuScope.of(context);
    final orders = OrdersScope.of(context);
    final bills = BillsScope.of(context);
    final tableSession = CustomerTableScope.of(context);

    void goWelcome() {
      tableSession.clear();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const WelcomePage()),
        (_) => false,
      );
    }

    return ListenableBuilder(
      listenable: Listenable.merge([menu, bills, orders, cart]),
      builder: (context, _) {
        final items = menu.customerItems;
        final filtered = _filter(items);
        final tableNumber = tableSession.tableNumber;
        final paidBills = tableNumber == null
            ? bills.paidBills
            : bills.paidForTable(tableNumber);
        final currentBill = cart.bill ??
            (tableNumber != null ? bills.unpaidBillForTable(tableNumber) : null);

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
              return;
            }
            if (navIndex == 4 || navIndex != 0) {
              setState(() => navIndex = 0);
              return;
            }
            if (selectedSection != MenuSection.all ||
                query.isNotEmpty ||
                categoryFilter != FoodCategory.all) {
              setState(() {
                selectedSection = MenuSection.all;
                query = '';
                categoryFilter = FoodCategory.all;
              });
            }
          },
          child: Scaffold(
          extendBody: true,
          backgroundColor: AppColors.brandBlack,
          body: Stack(
            fit: StackFit.expand,
            children: [
              const AppMeshBackground(),
              SafeArea(
                child: switch (navIndex) {
                  1 => ProfilePage(onSwitchRole: goWelcome),
                  2 => CartPage(
                      items: items,
                      cart: cart,
                      tableNumber: tableNumber,
                      onOrderNow: () async {
                        if (tableNumber == null || cart.quantities.isEmpty) return;
                        final lines = _cartLines(items, cart);
                        cart.orderNow(items);
                        final bill = cart.bill;
                        if (bill != null) {
                          orders.placeOrder(
                            tableNumber: tableNumber,
                            orderNumber: bill.orderNumber,
                            lines: lines,
                          );
                          bills.addLines(
                            tableNumber: tableNumber,
                            orderNumber: bill.orderNumber,
                            newLines: lines,
                          );
                          final itemCount =
                              lines.fold<int>(0, (sum, line) => sum + line.qty);
                          await AppNotifications.instance.showOrderPlaced(
                            tableNumber: tableNumber,
                            orderNumber: bill.orderNumber,
                            itemCount: itemCount,
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Order #${bill.orderNumber} sent to kitchen',
                                ),
                              ),
                            );
                          }
                        }
                        setState(() => navIndex = 4);
                      },
                    ),
                  3 => BillPage(
                      bill: currentBill,
                      paidBills: paidBills,
                      tableNumber: tableNumber,
                      onPayBill: currentBill == null || tableNumber == null
                          ? null
                          : () async {
                              final billToPay = currentBill;
                              final paid = bills.markPaid(
                                tableNumber,
                                fallbackBill: billToPay,
                              );
                              cart.payBill();
                              if (paid != null) {
                                await AppNotifications.instance.showBillPaid(
                                  tableNumber: tableNumber,
                                  orderNumber: paid.orderNumber,
                                  total: paid.total,
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Bill paid · ₹${paid.total}',
                                      ),
                                    ),
                                  );
                                }
                              }
                              setState(() => navIndex = 3);
                            },
                    ),
                  4 => CustomerOrderTrackPage(tableNumber: tableNumber),
                  _ => HomePage(
                      allItems: items,
                      filteredItems: filtered,
                      searchQuery: query,
                      categoryFilter: categoryFilter,
                      selected: selectedSection,
                      tableNumber: tableNumber,
                      onSelect: (c) => setState(() => selectedSection = c),
                      onQuery: (v) => setState(() => query = v),
                      onCategoryFilter: (c) => setState(() => categoryFilter = c),
                      onOpen: (item) => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProductDetailsPage(item: item),
                        ),
                      ),
                      onSwitchRole: goWelcome,
                    ),
                },
              ),
            ],
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
          floatingActionButton: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentRed.withValues(alpha: 0.45),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: FloatingActionButton(
              onPressed: () => setState(() => navIndex = 4),
              backgroundColor: AppColors.accentRed,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: const CircleBorder(),
              child: const Icon(Icons.restaurant_menu_rounded, size: 28),
            ),
          ),
          bottomNavigationBar: BottomBar(
            index: navIndex == 4 ? -1 : navIndex,
            cartItemCount: cart.totalItemCount,
            onChanged: (i) => setState(() => navIndex = i),
          ),
        ),
        );
      },
    );
  }
}
