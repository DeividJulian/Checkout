class SavedCard {
  final int id;
  final String cardHolder;
  final String cardNumber;
  final String expiryDate;
  final String paymentMethod;
  final DateTime updatedAt;

  const SavedCard({
    required this.id,
    required this.cardHolder,
    required this.cardNumber,
    required this.expiryDate,
    required this.paymentMethod,
    required this.updatedAt,
  });

  String get maskedNumber {
    final clean = cardNumber.replaceAll(' ', '');
    if (clean.length < 4) return '****';
    return '**** **** **** ${clean.substring(clean.length - 4)}';
  }

  factory SavedCard.fromMap(Map<String, dynamic> map) {
    final rawDate = map['updated_at'] as String?;
    return SavedCard(
      id: map['id'] as int,
      cardHolder: (map['card_holder'] as String?) ?? '',
      cardNumber: (map['card_number'] as String?) ?? '',
      expiryDate: (map['expiry_date'] as String?) ?? '',
      paymentMethod: (map['payment_method'] as String?) ?? '',
      updatedAt: rawDate == null ? DateTime.now() : DateTime.parse(rawDate),
    );
  }
}
