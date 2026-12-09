import 'package:flutter/material.dart';

import 'customer_table_controller.dart';

class CustomerTableScope extends InheritedNotifier<CustomerTableController> {
  const CustomerTableScope({
    super.key,
    required CustomerTableController controller,
    required super.child,
  }) : super(notifier: controller);

  static CustomerTableController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CustomerTableScope>();
    assert(scope != null, 'CustomerTableScope not found');
    return scope!.notifier!;
  }
}
