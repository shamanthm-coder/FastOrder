sealed class PaymentResult {
  const PaymentResult();
}

class PaymentSuccess extends PaymentResult {
  const PaymentSuccess({
    required this.provider,
    required this.paymentId,
    this.orderId,
    this.signature,
    this.raw,
  });

  final String provider;
  final String paymentId;
  final String? orderId;
  final String? signature;
  final Object? raw;
}

class PaymentCancelled extends PaymentResult {
  const PaymentCancelled();
}

class PaymentFailure extends PaymentResult {
  const PaymentFailure(this.message, {this.raw});

  final String message;
  final Object? raw;
}

abstract class PaymentGateway {
  Future<PaymentResult> pay({
    required int amountRupees,
    required int tableNumber,
    required int orderNumber,
    required String description,
  });

  void dispose();
}

