enum PaymentMethod { upi, debitCard, creditCard, netBanking }

enum PaymentStatus { created, success, failed, cancelled }

class PaymentOrder {
  const PaymentOrder({
    required this.orderId,
    required this.amountInr,
    required this.currency,
    required this.description,
    required this.status,
  });

  final String orderId;
  final int amountInr;
  final String currency; // INR
  final String description;
  final PaymentStatus status;
}

class PaymentVerification {
  const PaymentVerification({
    required this.orderId,
    required this.paymentId,
    required this.method,
    required this.status,
    required this.signature,
    this.failureReason,
  });

  final String orderId;
  final String paymentId;
  final PaymentMethod method;
  final PaymentStatus status;
  final String signature;
  final String? failureReason;
}
