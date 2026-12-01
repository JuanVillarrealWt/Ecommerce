import '../domain/cart_item.dart';
import '../domain/checkout_payment.dart';

class BlockedCustomerException implements Exception {
  const BlockedCustomerException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class CheckoutRepository {
  Future<CheckoutPayment> startCheckout(
    List<CartItem> items, {
    String? couponCode,
    String? savedAddressId,
  });
  Future<String> prepareConfirmation(String attemptId);
  Future<CheckoutPaymentStatus> getStatus(String attemptId);
}
