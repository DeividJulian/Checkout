import 'package:checkout/payment_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PaymentData toMap y fromMap funciona correctamente', () {
    final payment = PaymentData(
      id: 1,
      totalPrice: 2280,
      paymentMethod: 'Credit',
      cardNumber: '1234 5678 9876 5432',
      expiryDate: '12/28',
      cvv: '123',
      cardHolder: 'Deivid Moran',
      saveCard: true,
      promoCode: 'PROMO20-08',
      updatedAt: DateTime.parse('2026-03-04T18:00:00.000'),
    );

    final map = payment.toMap();
    final restored = PaymentData.fromMap(map);

    expect(restored.id, 1);
    expect(restored.totalPrice, 2280);
    expect(restored.paymentMethod, 'Credit');
    expect(restored.cardHolder, 'Deivid Moran');
    expect(restored.saveCard, true);
    expect(restored.promoCode, 'PROMO20-08');
  });
}
