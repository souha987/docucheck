import 'dart:convert';
import 'dart:typed_data';

import 'ocr_service_stub.dart' if (dart.library.js_interop) 'ocr_service_web.dart' as platform_ocr;

class ParsedDocumentMetadata {
  final String? title;
  final String? documentNumber;
  final DateTime? expiryDate;
  final String? category;

  const ParsedDocumentMetadata({
    this.title,
    this.documentNumber,
    this.expiryDate,
    this.category,
  });
}

class OcrService {
  /// Runs OCR on raw image bytes and returns the extracted written text.
  static Future<String> extractText(Uint8List imageBytes, String languageCode) async {
    final base64Image = base64Encode(imageBytes);
    return platform_ocr.recognizeTextFromBase64(base64Image, languageCode);
  }

  /// Parses extracted OCR text to suggest title, document number, expiry date, and category.
  static ParsedDocumentMetadata parseMetadata(String text) {
    final lines = text
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.length >= 3)
        .toList();

    final title = lines.isNotEmpty ? lines.first : null;

    // Look for document numbers like ID-2026-001, FAC-2026-88, N° 123456, etc.
    String? docNumber;
    final numberMatch = RegExp(
      r'\b([A-Z]{2,5}[-/]\d{2,4}[-/]\d{2,6}|[A-Z]{2}\d{6,10})\b',
    ).firstMatch(text.toUpperCase());
    if (numberMatch != null) {
      docNumber = numberMatch.group(1);
    } else {
      final explicitNo = RegExp(r'(?:N[°o]|No|Num[ée]ro|Ref)[:\s]+([A-Z0-9-]{4,20})', caseSensitive: false)
          .firstMatch(text);
      if (explicitNo != null) {
        docNumber = explicitNo.group(1);
      }
    }

    // Look for dates like DD/MM/YYYY or DD-MM-YYYY or YYYY-MM-DD
    DateTime? expiryDate;
    final dmyMatch = RegExp(r'\b(\d{2})[/.-](\d{2})[/.-](\d{4})\b').allMatches(text);
    for (final m in dmyMatch) {
      final day = int.tryParse(m.group(1)!);
      final month = int.tryParse(m.group(2)!);
      final year = int.tryParse(m.group(3)!);
      if (day != null && month != null && year != null && month >= 1 && month <= 12 && day >= 1 && day <= 31) {
        final candidate = DateTime(year, month, day);
        if (candidate.isAfter(DateTime.now().subtract(const Duration(days: 30)))) {
          expiryDate = candidate;
          break;
        }
      }
    }

    // Infer category from keywords
    final lower = text.toLowerCase();
    String? category;
    if (lower.contains('facture') || lower.contains('invoice') || lower.contains('montant') || lower.contains('total')) {
      category = 'Factures';
    } else if (lower.contains('passeport') || lower.contains('identit') || lower.contains('permis')) {
      category = 'Personnel';
    } else if (lower.contains('dipl') || lower.contains('universit') || lower.contains('attestation de scolarit')) {
      category = 'Scolaire';
    } else if (lower.contains('ordonnance') || lower.contains('médical') || lower.contains('santé')) {
      category = 'Médical';
    } else if (lower.contains('contrat') || lower.contains('assurance') || lower.contains('attestation')) {
      category = 'Administratif';
    }

    return ParsedDocumentMetadata(
      title: title,
      documentNumber: docNumber,
      expiryDate: expiryDate,
      category: category,
    );
  }
}
