import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ocr_scanner/domain/services/passbook_parser_service.dart';

void main() {
  group('PassbookParserService Tests', () {
    final parser = PassbookParserService();

    test('Parse basic passbook details', () {
      final text = "STATE BANK OF INDIA\nA/C No: 12345678901\nIFSC: SBIN0001234\nName: JANE DOE";
      final result = parser.parsePassbook(text);
      expect(result.accountNumber, '12345678901');
      expect(result.ifscCode, 'SBIN0001234');
      expect(result.accountHolderName, 'JANE DOE');
    });

    test('Parse passbook with OCR mistakes', () {
      final text = "A/c 1234S6789O1\nIFSC SBINOOO1234";
      final result = parser.parsePassbook(text);
      expect(result.accountNumber, '12345678901');
      expect(result.ifscCode, 'SBIN0001234');
    });
  });
}
