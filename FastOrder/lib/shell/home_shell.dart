import 'package:flutter/material.dart';

import '../core/notifications/app_notifications.dart';
import '../core/payments/fake_payment_gateway.dart';
import '../core/payments/payment_config.dart';
import '../core/payments/payment_gateway.dart';
import '../core/payments/razorpay_payment_gateway.dart';
import '../features/customer/presentation/pages/customer_tutorial_page.dart';
import '../core/theme/customer_theme.dart';
import '../core/widgets/app_loader.dart';
import '../features/customer/presentation/pages/table_select_page.dart';
import '../features/bill/presentation/pages/paid_bill_detail_page.dart';
import '../features/bill/presentation/pages/payment_success_page.dart';
import '../features/bill/domain/entities/bill_line.dart';
import '../features/bill/domain/entities/table_bill_record.dart';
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
  bool _restoredCart = false;
  bool _tutorialChecked = false;
  PaymentGateway? _payments;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreCartForTable());
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowTutorial());
  }

  PaymentGateway _paymentGateway() {
    final existing = _payments;
    if (existing != null) return existing;

    final gateway = PaymentConfig.useFakeGateway
        ? FakePaymentGateway()
        : RazorpayPaymentGateway();
    _payments = gateway;
    return gateway;
  }

  Future<void> _withBlockingLoader({
    required BuildContext context,
    required Future<void> Function() action,
  }) async {
    if (!mounted) return;
    final rootNav = Navigator.of(context, rootNavigator: true);
    var loaderOpen = false;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) {
        loaderOpen = true;
        return const Center(child: CircularProgressIndicator());
      },
    );
    try {
      await action();
    } finally {
      if (loaderOpen && mounted) {
        rootNav.pop();
      }
    }
  }

  void _showSnack(ScaffoldMessengerState messenger, String message) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _restoreCartForTable() {
    if (_restoredCart || !mounted) return;
    _restoredCart = true;
    final tableNumber = CustomerTableScope.of(context).tableNumber;
    if (tableNumber == null) return;
    final bills = BillsScope.of(context);
    final cart = CartScope.of(context);
    cart.clearSession();
    final unpaid = bills.unpaidBillForTable(tableNumber);
    if (unpaid != null) {
      cart.restoreBill(unpaid);
    }
  }

  @override
  void dispose() {
    _payments?.dispose();
    super.dispose();
  }

  Future<void> _maybeShowTutorial() async {
    if (_tutorialChecked || !mounted) return;
    _tutorialChecked = true;
    await CustomerTutorialPage.openIfNeeded(context);
  }

  List<FoodItem> _filter(List<FoodItem> items) {
    final q = query.trim().toLowerCase();
    return items.where((it) {
      final sectionOk =
          selectedSection == MenuSection.all ||
          it.menuSection == selectedSection;
      final categoryOk =
          categoryFilter == FoodCategory.all || it.category == categoryFilter;
      final qOk =
          q.isEmpty ||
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

  BillLine _billLineFor(
    CartController cart,
    FoodItem item,
    String cartKey,
    int qty,
  ) {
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

  String? _loadingMessage({
    required bool ordersLoading,
    required bool billsLoading,
  }) {
    if (navIndex == 4 && ordersLoading) return 'Loading your orders…';
    if (navIndex == 2 && billsLoading) return 'Loading bill…';
    return null;
  }

  bool _showLoader({required bool ordersLoading, required bool billsLoading}) {
    if (navIndex == 4 && ordersLoading) return true;
    if (navIndex == 2 && billsLoading) return true;
    return false;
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

    return Theme(
      data: CustomerTheme.data,
      child: ListenableBuilder(
        listenable: Listenable.merge([menu, bills, orders, cart]),
        builder: (context, _) {
          final displayItems = menu.displayItems;
          final orderableItems = menu.customerItems;
          final filtered = _filter(displayItems);
          final tableNumber = tableSession.tableNumber;
          final paidBills = tableNumber == null
              ? bills.paidBills
              : bills.paidForTable(tableNumber);
          final currentBill =
              cart.bill ??
              (tableNumber != null
                  ? bills.unpaidBillForTable(tableNumber)
                  : null);

          final loaderVisible = _showLoader(
            ordersLoading: orders.isLoading,
            billsLoading: bills.isLoading,
          );
          final loaderMessage = _loadingMessage(
            ordersLoading: orders.isLoading,
            billsLoading: bills.isLoading,
          );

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
              appBar: AppBar(
                title: const CustomerWordmark(),
                leading: navIndex == 2 || navIndex == 4
                    ? BackButton(onPressed: () => setState(() => navIndex = 3))
                    : null,
              ),
              body: Stack(
                fit: StackFit.expand,
                children: [
                  SafeArea(
                    child: switch (navIndex) {
                      1 => CartPage(
                        items: displayItems,
                        cart: cart,
                        tableNumber: tableNumber,
                        onOrderNow: () async {
                          if (tableNumber == null || cart.quantities.isEmpty) {
                            return;
                          }
                          final lines = _cartLines(orderableItems, cart);
                          cart.orderNow(orderableItems);
                          final bill = cart.bill;
                          if (bill != null) {
                            await orders.placeOrder(
                              tableNumber: tableNumber,
                              orderNumber: bill.orderNumber,
                              lines: lines,
                            );
                            await bills.addLines(
                              tableNumber: tableNumber,
                              orderNumber: bill.orderNumber,
                              newLines: lines,
                            );
                            final itemCount = lines.fold<int>(
                              0,
                              (sum, line) => sum + line.qty,
                            );
                            await AppNotifications.instance.showOrderPlaced(
                              tableNumber: tableNumber,
                              orderNumber: bill.orderNumber,
                              itemCount: itemCount,
                            );
                          }
                          setState(() => navIndex = 4);
                        },
                      ),
                      2 => BillPage(
                        bill: currentBill,
                        paidBills: paidBills,
                        tableNumber: tableNumber,
                        onPayBill:
                            tableNumber == null ||
                                currentBill == null ||
                                currentBill.lines.isEmpty
                            ? null
                            : () async {
                                final messenger = ScaffoldMessenger.of(context);
                                final billToPay = currentBill;

                                if (billToPay.lines.isEmpty) {
                                  _showSnack(
                                    messenger,
                                    'No unpaid bill to pay.',
                                  );
                                  return;
                                }

                                TableBillRecord? paidRecord;
                                await _withBlockingLoader(
                                  context: context,
                                  action: () async {
                                    final result = await _paymentGateway().pay(
                                      amountRupees: billToPay.total,
                                      tableNumber: tableNumber,
                                      orderNumber: billToPay.orderNumber,
                                      description:
                                          'Table $tableNumber · Order #${billToPay.orderNumber}',
                                    );

                                    if (!mounted) return;

                                    switch (result) {
                                      case PaymentSuccess():
                                        final paid = await bills.markPaid(
                                          tableNumber,
                                          fallbackBill: billToPay,
                                        );
                                        paidRecord = paid;
                                        cart.payBill();
                                        if (paid != null) {
                                          await AppNotifications.instance
                                              .showBillPaid(
                                                tableNumber: tableNumber,
                                                orderNumber: paid.orderNumber,
                                                total: paid.total,
                                              );
                                        }
                                        if (mounted)
                                          setState(() => navIndex = 2);
                                      case PaymentCancelled():
                                        _showSnack(
                                          messenger,
                                          'Payment cancelled.',
                                        );
                                      case PaymentFailure(:final message):
                                        _showSnack(
                                          messenger,
                                          message.isEmpty
                                              ? 'Payment failed.'
                                              : message,
                                        );
                                    }
                                  },
                                );
                                if (!context.mounted) return;
                                final receipt = paidRecord;
                                if (receipt != null) {
                                  await Navigator.of(context).push<void>(
                                    MaterialPageRoute<void>(
                                      builder: (_) => PaymentSuccessPage(
                                        record: receipt,
                                        isTestPayment:
                                            PaymentConfig.useFakeGateway,
                                        onViewReceipt: (context) =>
                                            Navigator.of(
                                              context,
                                            ).pushReplacement(
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    PaidBillDetailPage(
                                                      record: receipt,
                                                    ),
                                              ),
                                            ),
                                      ),
                                    ),
                                  );
                                }
                              },
                      ),
                      3 => ProfilePage(
                        onSwitchRole: goWelcome,
                        onTrackOrder: () => setState(() => navIndex = 4),
                        onViewBills: () => setState(() => navIndex = 2),
                        onChangeTable: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => const TableSelectPage(),
                            ),
                          );
                        },
                      ),
                      4 => CustomerOrderTrackPage(tableNumber: tableNumber),
                      _ => HomePage(
                        menuHydrated: menu.isHydrated,
                        filteredItems: filtered,
                        searchQuery: query,
                        categoryFilter: categoryFilter,
                        selected: selectedSection,
                        tableNumber: tableNumber,
                        onSelect: (c) => setState(() => selectedSection = c),
                        onQuery: (v) => setState(() => query = v),
                        onCategoryFilter: (c) =>
                            setState(() => categoryFilter = c),
                        onOpen: (item) => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ProductDetailsPage(item: item),
                          ),
                        ),
                      ),
                    },
                  ),
                  AppLoadingOverlay(
                    visible: loaderVisible,
                    message: loaderMessage ?? 'Loading…',
                  ),
                ],
              ),
              bottomNavigationBar: BottomBar(
                index: navIndex,
                cartItemCount: cart.totalItemCount,
                onChanged: (i) => setState(() => navIndex = i),
              ),
            ),
          );
        },
      ),
    );
  }
}
