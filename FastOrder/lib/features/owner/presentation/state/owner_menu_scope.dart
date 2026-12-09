import 'package:flutter/material.dart';

import 'owner_menu_controller.dart';

class OwnerMenuScope extends InheritedNotifier<OwnerMenuController> {
  const OwnerMenuScope({
    super.key,
    required OwnerMenuController controller,
    required super.child,
  }) : super(notifier: controller);

  static OwnerMenuController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<OwnerMenuScope>();
    assert(scope != null, 'OwnerMenuScope not found');
    return scope!.notifier!;
  }
}
