import 'dart:async';
import 'dart:math';

import 'payment_gateway.dart';

class FakePaymentGateway implements PaymentGateway {
  FakePaymentGateway({
    Duration simulatedDelay = const Duration(milliseconds: 400),
  }) : _delay = simulatedDelay;

  final Duration _delay;
  final _rng = Random();

  @override
  Future<PaymentResult> pay({
    required int amountRupees,
    required int tableNumber,
    required int orderNumber,
    required String description,
  }) async {
    await Future<void>.delayed(_delay);
    final id = 'fake_${DateTime.now().millisecondsSinceEpoch}_${_rng.nextInt(999999)}';
    return PaymentSuccess(provider: 'fake', paymentId: id);
  }

  @override
  void dispose() {}
}

