import '../../data/models/card_details.dart';

class CardParserService {
  CardDetails parseCard(String rawText) {
    List<String> lines = rawText.split('\n');

    String cardNumber = '';
    String expiryDate = '';
    String holderName = '';
    bool isValid = false;
    
    int cardNumberLineIndex = -1;
    int expiryDateLineIndex = -1;

    for (int i = 0; i < lines.length; i++) {
      String line = lines[i];

      if (cardNumber.isEmpty) {
        String possibleCardNum = _extractCardNumber(line);
        if (possibleCardNum.isNotEmpty) {
          cardNumber = possibleCardNum;
          isValid = isValidCard(cardNumber);
          cardNumberLineIndex = i;
        }
      }

      if (expiryDate.isEmpty) {
        String possibleExpiry = _extractExpiryDate(line);
        if (possibleExpiry.isNotEmpty) {
          expiryDate = possibleExpiry;
          expiryDateLineIndex = i;
          
          // Check if OCR merged the name on the same line as expiry date (e.g., "12/25 JOHN DOE")
          String textAfter = _getTextAfterExpiry(line);
          if (_isLikelyHolderName(textAfter)) {
            holderName = textAfter.trim();
          }
        }
      }
    }
    
    if (holderName.isEmpty) {
      // STRICT LOGIC: The name must appear AFTER the expiry date or at least AFTER the card number.
      int startIndex = 0;
      if (expiryDateLineIndex != -1) {
        startIndex = expiryDateLineIndex + 1;
      } else if (cardNumberLineIndex != -1) {
        startIndex = cardNumberLineIndex + 1;
      }

      for (int i = startIndex; i < lines.length; i++) {
        String line = lines[i];
        if (_isLikelyHolderName(line) && !line.replaceAll(RegExp(r'\s'), '').contains(cardNumber)) {
          holderName = line.trim();
          break;
        }
      }
    }
    
    String maskedCardNumber = _maskCardNumber(cardNumber);

    return CardDetails(
      cardNumber: cardNumber,
      maskedCardNumber: maskedCardNumber,
      expiryDate: expiryDate,
      holderName: holderName,
      isValid: isValid,
    );
  }

  String _getTextAfterExpiry(String line) {
    // Strips out digits, slashes, and common date keywords to see if a name is left over
    String text = line.toUpperCase();
    text = text.replaceAll(RegExp(r'VALID|THRU|TILL|EXP|EXPIRES|EXPIRY|MONTH|YEAR|DATE|FROM|CVV|CVC'), '');
    text = text.replaceAll(RegExp(r'[0-9\/\-\\]'), '');
    return text.trim();
  }

  String _extractCardNumber(String line) {
    String normalized = line.replaceAll('O', '0').replaceAll('I', '1').replaceAll('l', '1').replaceAll('S', '5');
    
    RegExp cardExp = RegExp(r'(?:\d[\W_]*){13,19}');
    var match = cardExp.firstMatch(normalized);
    if (match != null) {
      String possibleNum = match.group(0)!.replaceAll(RegExp(r'\D'), '');
      if (possibleNum.length >= 13 && possibleNum.length <= 19) {
        return possibleNum;
      }
    }
    return '';
  }

  bool isValidCard(String cardNumber) {
    if (cardNumber.isEmpty || cardNumber.length < 13) return false;
    
    int sum = 0;
    bool alternate = false;
    for (int i = cardNumber.length - 1; i >= 0; i--) {
      int? n = int.tryParse(cardNumber[i]);
      if (n == null) return false;

      if (alternate) {
        n *= 2;
        if (n > 9) {
          n = (n % 10) + 1;
        }
      }
      sum += n;
      alternate = !alternate;
    }
    return (sum % 10 == 0);
  }

  String _extractExpiryDate(String line) {
    // Replace common OCR mistakes for dates (O->0, S->5, l/I->1)
    String normalized = line.toUpperCase().replaceAll('O', '0').replaceAll('S', '5').replaceAll('L', '1').replaceAll('I', '1');

    // Matches 01-12 followed by a separator (slash, dash, backslash) and 2 or 4 digits.
    // (?:^|[^\d]) ensures the date is not extracted from the middle of a long number.
    RegExp exp = RegExp(r'(?:^|[^\d])(0[1-9]|1[0-2])\s*[\/\-\\]\s*([0-9]{2}|20[0-9]{2})(?:[^\d]|$)');
    var match = exp.firstMatch(normalized);
    if (match != null) {
      String year = match.group(2)!;
      if (year.length == 4) year = year.substring(2);
      return '${match.group(1)}/$year';
    }

    // Fallback: If the line explicitly contains "VALID", "THRU", or "EXP", the OCR might have missed the slash 
    // or read it as a space, or even as a '7'.
    if (normalized.contains('VALID') || normalized.contains('THRU') || normalized.contains('EXP')) {
      RegExp fallback = RegExp(r'(?:^|[^\d])(0[1-9]|1[0-2])[\s\/\-\\7]*([0-9]{2})(?:[^\d]|$)');
      var fbMatch = fallback.firstMatch(normalized);
      if (fbMatch != null) {
         return '${fbMatch.group(1)}/${fbMatch.group(2)}';
      }
    }

    return '';
  }

  bool _isLikelyHolderName(String line) {
    String text = line.trim();
    if (text.isEmpty) return false;
    
    // Must be between 5 and 30 characters
    if (text.length < 5 || text.length > 30) return false;

    // Must contain ONLY letters, spaces, dots, or hyphens (no numbers or special characters)
    if (!RegExp(r"^[A-Za-z\s\.\-]+$").hasMatch(text)) return false;

    // Must have at least two words (First Name, Last Name)
    List<String> words = text.split(RegExp(r'\s+'));
    if (words.length < 2) return false;

    // Reject if it's just random single characters (like "A B C D")
    int maxLength = words.map((w) => w.replaceAll(RegExp(r'[^A-Za-z]'), '').length).reduce((a, b) => a > b ? a : b);
    if (maxLength < 3) return false;

    List<String> avoidWords = [
      'VALID', 'THRU', 'TILL', 'EXPIRES', 'EXPIRY', 'MONTH', 'YEAR', 'DATE', 'FROM',
      'CREDIT', 'DEBIT', 'VISA', 'MASTERCARD', 'MASTER', 'MAESTRO', 'BANK', 'CARD',
      'RUPAY', 'PLATINUM', 'GOLD', 'SIGNATURE', 'INTERNATIONAL', 'CVV', 'CVC',
      'INDIA', 'CUSTOMER', 'MEMBER', 'SINCE', 'ELECTRONIC', 'USE', 'GOOD',
      'ONLY', 'AUTHORIZED', 'NOT', 'TRANSFERABLE', 'DOMESTIC', 'ISSUED',
      'CLASSIC', 'BUSINESS', 'CORPORATE', 'GLOBAL', 'PREPAID',
      'REWARD', 'PAYMENT', 'NETWORK', 'DISCOVER', 'AMEX', 'AMERICAN'
    ];
    
    String upperText = text.toUpperCase();
    for (String word in avoidWords) {
      if (upperText.contains(word)) return false;
    }

    return true;
  }

  String _maskCardNumber(String cardNumber) {
    if (cardNumber.length < 4) return cardNumber;
    String last4 = cardNumber.substring(cardNumber.length - 4);
    return 'XXXX XXXX XXXX $last4';
  }
}
