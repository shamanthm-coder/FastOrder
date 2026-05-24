import 'package:flutter/material.dart';

import 'bills_controller.dart';

class BillsScope extends InheritedNotifier<BillsController> {
  const BillsScope({
    super.key,
    required BillsController controller,
    required super.child,
  }) : super(notifier: controller);

  static BillsController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<BillsScope>();
    assert(scope != null, 'BillsScope not found');
    return scope!.notifier!;
  }
}
