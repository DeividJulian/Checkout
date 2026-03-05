class PaymentData {
  final int? id;
  final double totalPrice;
  final String paymentMethod;
  final String cardNumber;
  final String expiryDate;
  final String cvv;
  final String cardHolder;
  final bool saveCard;
  final String promoCode;
  final DateTime updatedAt;

  const PaymentData({
    this.id,
    required this.totalPrice,
    required this.paymentMethod,
    required this.cardNumber,
    required this.expiryDate,
    required this.cvv,
    required this.cardHolder,
    required this.saveCard,
    required this.promoCode,
    required this.updatedAt,
  });

  PaymentData copyWith({
    int? id,
    double? totalPrice,
    String? paymentMethod,
    String? cardNumber,
    String? expiryDate,
    String? cvv,
    String? cardHolder,
    bool? saveCard,
    String? promoCode,
    DateTime? updatedAt,
  }) {
    return PaymentData(
      id: id ?? this.id,
      totalPrice: totalPrice ?? this.totalPrice,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      cardNumber: cardNumber ?? this.cardNumber,
      expiryDate: expiryDate ?? this.expiryDate,
      cvv: cvv ?? this.cvv,
      cardHolder: cardHolder ?? this.cardHolder,
      saveCard: saveCard ?? this.saveCard,
      promoCode: promoCode ?? this.promoCode,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'total_price': totalPrice,
      'payment_method': paymentMethod,
      'card_number': cardNumber,
      'expiry_date': expiryDate,
      'cvv': cvv,
      'card_holder': cardHolder,
      'save_card': saveCard ? 1 : 0,
      'promo_code': promoCode,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory PaymentData.fromMap(Map<String, dynamic> map) {
    final rawDate = map['updated_at'] as String?;
    return PaymentData(
      id: map['id'] as int?,
      totalPrice: ((map['total_price'] as num?) ?? 0).toDouble(),
      paymentMethod: (map['payment_method'] as String?) ?? 'Credit',
      cardNumber: (map['card_number'] as String?) ?? '',
      expiryDate: (map['expiry_date'] as String?) ?? '',
      cvv: (map['cvv'] as String?) ?? '',
      cardHolder: (map['card_holder'] as String?) ?? '',
      saveCard: (map['save_card'] ?? 0) == 1,
      promoCode: (map['promo_code'] as String?) ?? '',
      updatedAt: rawDate == null ? DateTime.now() : DateTime.parse(rawDate),
    );
  }
}
