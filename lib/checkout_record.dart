import 'cart_item.dart';
import 'payment_data.dart';

class CheckoutRecord {
  final PaymentData paymentData;
  final List<CartItem> items;

  const CheckoutRecord({
    required this.paymentData,
    required this.items,
  });
}
