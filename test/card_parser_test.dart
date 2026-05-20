import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ocr_scanner/domain/services/card_parser_service.dart';

void main() {
  group('CardParserService Tests', () {
    final parser = CardParserService();

    test('Parse valid card number', () {
      final text = "BANK\n4242 4242 4242 4242\n12/25\nJOHN DOE";
      final result = parser.parseCard(text);
      expect(result.cardNumber, '4242424242424242');
      expect(result.expiryDate, '12/25');
      expect(result.holderName, 'JOHN DOE');
      expect(result.isValid, true);
    });

    test('Parse card number with OCR mistakes', () {
      final text = "4242 4242 4242 424S\n12-25\nJANE SMITH";
      final result = parser.parseCard(text);
      expect(result.cardNumber, '4242424242424245');
      expect(result.expiryDate, '12/25');
      expect(result.holderName, 'JANE SMITH');
    });
    
    test('Luhn Validation', () {
      expect(parser.isValidCard('4242424242424242'), true);
      expect(parser.isValidCard('4242424242424243'), false);
    });
  });
}
