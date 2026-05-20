import 'package:flutter/foundation.dart';
import '../../data/models/bank_details.dart';

class PassbookParserService {
  BankDetails parsePassbook(String rawText) {
    debugPrint("=== RAW OCR TEXT ===");
    debugPrint(rawText);

    String cleanedText = cleanOCRText(rawText);
    debugPrint("=== CLEANED OCR TEXT ===");
    debugPrint(cleanedText);

    List<String> lines = cleanedText.split('\n');

    String accountNumber = extractAccountNumber(lines);
    String ifscCode = extractIFSC(cleanedText); 
    String accountHolderName = extractHolderName(lines);

    return BankDetails(
      accountHolderName: accountHolderName,
      accountNumber: accountNumber,
      ifscCode: ifscCode,
    );
  }

  String cleanOCRText(String rawText) {
    String text = rawText.toUpperCase();
    List<String> cleanedLines = [];
    List<String> originalLines = rawText.split('\n');
    
    for (String line in originalLines) {
      String l = line.toUpperCase().trim();
      if (l.isEmpty) continue;
      l = l.replaceAll(RegExp(r'\s+'), ' ');
      if (!cleanedLines.contains(l)) {
        cleanedLines.add(l);
      }
    }
    return cleanedLines.join('\n');
  }

  String extractIFSC(String rawText) {
    rawText = rawText.toUpperCase();
    List<String> lines = rawText.split('\n');
    List<String> keywords = ['IFSC', 'RTGS', 'NEFT', 'CODE', 'BRANCH'];

    // We look for 4 letters, then a "bridge" character, then 6 alphanumerics
    final ifscRegex = RegExp(r'([A-Z]{4})[A-Z0-9O]\s*([A-Z0-9]{6})');

    List<String> candidates = [];

    // Step 1: Keyword-based scan
    for (String line in lines) {
      if (keywords.any((k) => line.contains(k))) {
        Iterable<Match> matches = ifscRegex.allMatches(line);
        for (var m in matches) {
          String val = fixIFSC(m.group(1)! + m.group(2)!);
          if (isValidIFSC(val)) candidates.add(val);
        }
      }
    }

    // Step 2: Global scan
    if (candidates.isEmpty) {
      Iterable<Match> matches = ifscRegex.allMatches(rawText);
      for (var m in matches) {
        String val = fixIFSC(m.group(1)! + m.group(2)!);
        if (isValidIFSC(val)) candidates.add(val);
      }
    }

    if (candidates.isEmpty) return '';
    
    candidates = candidates.toSet().toList();
    debugPrint("Candidate IFSCs: $candidates");
    return candidates.first;
  }

  String fixIFSC(String value) {
    value = value.replaceAll(' ', '').toUpperCase();
    
    // If it's 10 chars, it's group(1) + group(2). The middle 0 is implicit.
    if (value.length == 10) {
      String first4 = value.substring(0, 4);
      String last6 = value.substring(4).replaceAll('O', '0').replaceAll('I', '1').replaceAll('S', '5');
      return first4 + '0' + last6;
    }
    
    // If it's 11 chars, force 5th to 0 and fix others
    if (value.length == 11) {
      String first4 = value.substring(0, 4);
      String last6 = value.substring(5).replaceAll('O', '0').replaceAll('I', '1').replaceAll('S', '5');
      return first4 + '0' + last6;
    }
    
    return value;
  }

  bool isValidIFSC(String ifsc) {
    return RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(ifsc);
  }

  String extractAccountNumber(List<String> lines) {
    List<Map<String, dynamic>> candidates = [];

    for (int i = 0; i < lines.length; i++) {
      String originalLine = lines[i];
      Iterable<Match> matches = RegExp(r'[0-9OISL]{9,18}').allMatches(originalLine.replaceAll(' ', ''));
      
      for (Match m in matches) {
        String rawCandidate = m.group(0)!;
        int lettersCount = RegExp(r'[OISL]').allMatches(rawCandidate).length;
        if (lettersCount > rawCandidate.length / 2) continue;

        String candidate = rawCandidate.replaceAll('O', '0')
                                       .replaceAll('S', '5')
                                       .replaceAll('I', '1')
                                       .replaceAll('L', '1');
        
        int score = 0;
        if (candidate.length >= 11 && candidate.length <= 16) score += 30;
        if (candidate.length == 10 && RegExp(r'^[6-9]').hasMatch(candidate)) score -= 50;
        if (originalLine.contains('A/C') || originalLine.contains('ACCOUNT') || originalLine.contains('AC NO')) score += 50;
        
        if (i > 0 && (lines[i-1].contains('A/C') || lines[i-1].contains('ACCOUNT'))) score += 40;
        if (originalLine.contains('PHONE') || originalLine.contains('MOBILE') || originalLine.contains('DATE')) score -= 100;

        candidates.add({'number': candidate, 'score': score});
      }
    }

    if (candidates.isEmpty) return '';
    candidates.sort((a, b) => b['score'].compareTo(a['score']));
    return candidates.first['score'] > 0 ? candidates.first['number'] : '';
  }

  String extractHolderName(List<String> lines) {
    List<Map<String, dynamic>> candidates = [];

    List<String> garbageWords = [
      'BANK', 'IFSC', 'SAVINGS', 'CURRENT', 'MICR', 'BALANCE', 'PASSBOOK', 
      'STATE', 'INDIA', 'RUPEES', 'PHONE', 'CODE', 'PAN', 'CKYC', 'PPO',
      'FACILITY', 'DATE', 'ID', 'NUMBER', 'ACCOUNT', 'NO', 'A/C', 'NOMINEE',
      'ADDRESS', 'BRANCH', 'EMAIL', 'CUSTOMER'
    ];

    for (int i = 0; i < lines.length; i++) {
      String line = lines[i];
      
      String cleanName = line.replaceAll(RegExp(r'.*NAME\s*[:-]*\s*'), '')
                             .replaceAll(RegExp(r'.*A/C\s*[:-]*\s*'), '')
                             .trim();

      if (!RegExp(r'^[A-Z\s\.\-]+$').hasMatch(cleanName)) continue;

      List<String> words = cleanName.split(RegExp(r'\s+'));
      if (words.isEmpty) continue;

      int score = 0;
      if (words.length >= 2) score += 30;
      if (line.contains('NAME') || line.contains('HOLDER')) score += 60;
      if (i > 0 && (lines[i-1].contains('NAME') || lines[i-1].contains('HOLDER'))) score += 40;

      bool hasAvoidWord = false;
      for (String word in garbageWords) {
        if (cleanName.contains(word)) {
          score -= 100;
          hasAvoidWord = true;
          break;
        }
      }
      if (hasAvoidWord) continue;
      
      if (line.contains('NOMINEE') || line.contains('BRANCH') || line.contains('ADDRESS')) score -= 200;

      candidates.add({'name': cleanName, 'score': score});
    }

    if (candidates.isEmpty) return '';
    candidates.sort((a, b) => b['score'].compareTo(a['score']));
    return candidates.first['score'] > 0 ? candidates.first['name'] : '';
  }
}
