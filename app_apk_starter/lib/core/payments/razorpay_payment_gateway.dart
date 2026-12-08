import 'dart:async';

import 'package:razorpay_flutter/razorpay_flutter.dart';

import 'payment_config.dart';
import 'payment_gateway.dart';

class RazorpayPaymentGateway implements PaymentGateway {
  RazorpayPaymentGateway() : _razorpay = Razorpay();

  final Razorpay _razorpay;
  Completer<PaymentResult>? _pending;

  @override
  Future<PaymentResult> pay({
    required int amountRupees,
    required int tableNumber,
    required int orderNumber,
    required String description,
  }) async {
    if (_pending != null) {
      return const PaymentFailure('Payment already in progress');
    }
    if (!PaymentConfig.isRazorpayConfigured) {
      return const PaymentFailure('Razorpay is not configured (missing RAZORPAY_KEY_ID)');
    }

    final pending = Completer<PaymentResult>();
    _pending = pending;

    void completeOnce(PaymentResult result) {
      if (pending.isCompleted) return;
      pending.complete(result);
      _pending = null;
      _razorpay.clear();
    }

    _razorpay.on(
      Razorpay.EVENT_PAYMENT_SUCCESS,
      (PaymentSuccessResponse r) => completeOnce(
        PaymentSuccess(
          provider: 'razorpay',
          paymentId: r.paymentId ?? '',
          orderId: r.orderId,
          signature: r.signature,
          raw: r,
        ),
      ),
    );
    _razorpay.on(
      Razorpay.EVENT_PAYMENT_ERROR,
      (PaymentFailureResponse r) => completeOnce(
        PaymentFailure(r.message ?? 'Payment failed', raw: r),
      ),
    );
    _razorpay.on(
      Razorpay.EVENT_EXTERNAL_WALLET,
      (_) => completeOnce(const PaymentCancelled()),
    );

    final options = <String, Object?>{
      'key': PaymentConfig.razorpayKeyId,
      'amount': amountRupees * 100, // paise
      'name': PaymentConfig.merchantName.isNotEmpty
          ? PaymentConfig.merchantName
          : 'Fast Order',
      'description': description,
      'prefill': <String, Object?>{
        if (PaymentConfig.supportEmail.isNotEmpty) 'email': PaymentConfig.supportEmail,
        if (PaymentConfig.supportPhone.isNotEmpty) 'contact': PaymentConfig.supportPhone,
      },
      'notes': <String, Object?>{
        'table': tableNumber.toString(),
        'order_number': orderNumber.toString(),
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      completeOnce(PaymentFailure(e.toString(), raw: e));
    }

    return pending.future;
  }

  @override
  void dispose() {
    _pending?.complete(const PaymentCancelled());
    _pending = null;
    _razorpay.clear();
  }
}

