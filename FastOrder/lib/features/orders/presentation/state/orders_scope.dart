import 'package:flutter/material.dart';

import 'orders_controller.dart';

class OrdersScope extends InheritedNotifier<OrdersController> {
  const OrdersScope({
    super.key,
    required OrdersController controller,
    required super.child,
  }) : super(notifier: controller);

  static OrdersController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<OrdersScope>();
    assert(scope != null, 'OrdersScope not found');
    return scope!.notifier!;
  }
}
