class CardDetails {
  final String cardNumber;
  final String maskedCardNumber;
  final String expiryDate;
  final String holderName;
  final bool isValid;

  CardDetails({
    required this.cardNumber,
    required this.maskedCardNumber,
    required this.expiryDate,
    required this.holderName,
    required this.isValid,
  });

  factory CardDetails.empty() {
    return CardDetails(
      cardNumber: '',
      maskedCardNumber: '',
      expiryDate: '',
      holderName: '',
      isValid: false,
    );
  }
}
