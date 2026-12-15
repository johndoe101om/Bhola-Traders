// lib/services/upi_screenshot_parser.dart
import 'dart:math';
import '../data/local/local_database.dart';

/// Ranked candidate when matching an OCR screenshot against saved beneficiaries.
class BeneficiaryMatchCandidate {
  final BeneficiariesTableData beneficiary;
  final int score; // 0..100
  final String reason;

  const BeneficiaryMatchCandidate({
    required this.beneficiary,
    required this.score,
    required this.reason,
  });
}

/// Ranked candidate when matching an OCR screenshot against saved contacts.
class ContactMatchCandidate {
  final ContactsTableData contact;
  final int score; // 0..100
  final String reason;

  const ContactMatchCandidate({
    required this.contact,
    required this.score,
    required this.reason,
  });
}

/// Structured fields extracted from a PhonePe / GPay / Paytm / UPI screenshot.
class ParsedUpiReceipt {
  final double? amount;
  final String? payeeName;
  final String? receiverMobile;
  final String? senderName;
  final String? upiId;
  final String? utrReference;
  final String? accountLast4;
  final String? ifscCode;
  final DateTime paymentDate;
  final String? paymentTime;
  final String status; // 'done' | 'pending' | 'failed'
  final String sourceApp;
  final String paymentChannel;
  final String rawText;
  final List<BeneficiaryMatchCandidate> candidates;
  final List<ContactMatchCandidate> contactCandidates;

  const ParsedUpiReceipt({
    required this.amount,
    required this.payeeName,
    this.receiverMobile,
    this.senderName,
    required this.upiId,
    required this.utrReference,
    required this.accountLast4,
    required this.ifscCode,
    required this.paymentDate,
    required this.paymentTime,
    required this.status,
    required this.sourceApp,
    required this.paymentChannel,
    required this.rawText,
    required this.candidates,
    this.contactCandidates = const [],
  });

  BeneficiaryMatchCandidate? get bestMatch =>
      candidates.isEmpty ? null : candidates.first;

  ContactMatchCandidate? get bestContactMatch =>
      contactCandidates.isEmpty ? null : contactCandidates.first;

  /// Resolved mobile number preferring screenshot digits, then matched contact/beneficiary.
  String? get resolvedReceiverMobile {
    if (receiverMobile != null && receiverMobile!.isNotEmpty) {
      return receiverMobile;
    }
    if (bestContactMatch != null && bestContactMatch!.score >= 70) {
      return bestContactMatch!.contact.phone;
    }
    if (bestMatch != null &&
        bestMatch!.score >= 70 &&
        bestMatch!.beneficiary.phone != null &&
        bestMatch!.beneficiary.phone!.isNotEmpty) {
      return bestMatch!.beneficiary.phone;
    }
    return null;
  }

  /// True only when a unique, high-confidence beneficiary OR contact match and
  /// valid positive non-failed amount were detected.
  bool get isHighConfidenceUniqueMatch {
    if (status == 'failed' || amount == null || amount! <= 0) return false;
    final top = bestMatch;
    if (top != null && top.score >= 82) {
      if (candidates.length > 1) {
        final second = candidates[1];
        if (top.score >= 95 && second.score < 95) return true;
        if ((top.score - second.score) < 15) return false;
      }
      return true;
    }

    // If no Word bank beneficiary matched strongly, check unique Contact match
    final topContact = bestContactMatch;
    if (topContact != null && topContact.score >= 86) {
      if (contactCandidates.length > 1 &&
          (topContact.score - contactCandidates[1].score) < 15) {
        return false;
      }
      return true;
    }

    return false;
  }
}

/// Pure Dart offline parser for Indian UPI & Bank Transfer screenshots.
class UpiScreenshotParser {
  UpiScreenshotParser._();

  static const Set<String> _noiseWords = {
    'mr',
    'mrs',
    'ms',
    'smt',
    'shri',
    'sri',
    'dr',
    'so',
    's/o',
    'do',
    'd/o',
    'wo',
    'w/o',
    'late',
    'lt',
  };

  static const Set<String> _nonPayeeLines = {
    'paid to',
    'sent to',
    'money sent to',
    'transfer to',
    'to',
    'from',
    'paid by',
    'debited from',
    'sent by',
    'completed',
    'payment successful',
    'transaction successful',
    'paid successfully',
    'payment pending',
    'pending',
    'failed',
    'payment failed',
    'phonepe',
    'google pay',
    'gpay',
    'paytm',
    'bhim',
    'powered by upi',
    'transfer details',
    'transaction details',
    'view details',
    'share receipt',
    'check balance',
    'repeat payment',
    'split bill',
  };

  static final RegExp _emailSkipDomains = RegExp(
    r'@(gmail|yahoo|outlook|hotmail|icloud|proton)\.',
    caseSensitive: false,
  );

  static ParsedUpiReceipt parse(
    String rawText,
    List<BeneficiariesTableData> beneficiaries, {
    List<ContactsTableData> contacts = const [],
    List<String>? orderedLines,
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final lines = (orderedLines ?? rawText.split(RegExp(r'\r?\n')))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final joined = lines.join('\n');

    final sourceApp = _detectSourceApp(joined);
    final status = _detectStatus(joined);
    final upiId = _extractUpiId(joined);
    final ifscCode = _extractIfsc(joined);
    final utrReference = _extractUtr(lines);
    final accountLast4 = _extractPayeeAccountLast4(lines);
    final payeeName = _extractPayeeName(lines, upiId: upiId);
    final receiverMobile = _extractReceiverMobile(lines, upiId: upiId);
    final senderName = _extractSenderName(lines);
    final amount = _extractAmount(lines);
    final paymentDate = _extractDate(joined, clock);
    final paymentTime = _extractTime(joined);
    final channel = _detectChannel(joined, upiId: upiId);

    final candidates = rankBeneficiaries(
      beneficiaries,
      payeeName: payeeName,
      upiId: upiId,
      accountLast4: accountLast4,
      mobileNumber: receiverMobile,
      rawText: joined,
    );

    final contactCandidates = rankContacts(
      contacts,
      payeeName: payeeName,
      upiId: upiId,
      mobileNumber: receiverMobile,
      rawText: joined,
    );

    return ParsedUpiReceipt(
      amount: amount,
      payeeName: payeeName,
      receiverMobile: receiverMobile,
      senderName: senderName,
      upiId: upiId,
      utrReference: utrReference,
      accountLast4: accountLast4,
      ifscCode: ifscCode,
      paymentDate: paymentDate,
      paymentTime: paymentTime,
      status: status,
      sourceApp: sourceApp,
      paymentChannel: channel,
      rawText: joined,
      candidates: candidates,
      contactCandidates: contactCandidates,
    );
  }

  static String _detectSourceApp(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('phonepe')) return 'PhonePe';
    if (lower.contains('google pay') ||
        lower.contains('gpay') ||
        lower.contains('google transaction id')) {
      return 'Google Pay';
    }
    if (lower.contains('paytm')) return 'Paytm';
    if (lower.contains('bhim')) return 'BHIM';
    if (lower.contains('amazon pay')) return 'Amazon Pay';
    return 'UPI';
  }

  static String _detectChannel(String text, {String? upiId}) {
    final lower = text.toLowerCase();
    if (lower.contains('neft')) return 'neft';
    if (lower.contains('rtgs')) return 'rtgs';
    if (lower.contains('imps')) return 'imps';
    if (upiId != null || lower.contains('upi')) return 'upi';
    if (lower.contains('bank transfer')) return 'bank_transfer';
    return 'upi';
  }

  static String _detectStatus(String text) {
    final lower = text.toLowerCase();
    if (RegExp(
      r'(payment\s+failed|transaction\s+failed|declined|\bfailed\b)',
    ).hasMatch(lower)) {
      return 'failed';
    }
    if (RegExp(
      r'(\bpending\b|processing|in\s+progress|awaiting\s+confirmation)',
    ).hasMatch(lower)) {
      return 'pending';
    }
    if (RegExp(
      r'(transaction\s+successful|payment\s+successful|paid\s+successfully|money\s+sent|\bcompleted\b|\bsuccess\b|\bpaid\b)',
    ).hasMatch(lower)) {
      return 'done';
    }
    return 'done';
  }

  static String? _extractUpiId(String text) {
    final matches =
        RegExp(r'\b([a-zA-Z0-9._\-]{2,}@[a-zA-Z0-9]{2,})\b').allMatches(text);
    for (final m in matches) {
      final candidate = m.group(1)!;
      if (_emailSkipDomains.hasMatch(candidate)) continue;
      return candidate.toLowerCase();
    }
    return null;
  }

  static String? _extractIfsc(String text) {
    final match = RegExp(r'\b([A-Z]{4}0[A-Z0-9]{6})\b').firstMatch(text);
    return match?.group(1);
  }

  static String? _extractReceiverMobile(List<String> lines, {String? upiId}) {
    final phonePattern =
        RegExp(r'(?<!\d)(?:\+?91[\s\-]?)?([6-9]\d{4}[\s\-]?\d{5})(?!\d)');
    bool inSenderSection = false;

    for (final line in lines) {
      final lower = line.toLowerCase();
      if (lower.contains('debited from') ||
          lower.startsWith('from') ||
          lower.startsWith('paid by') ||
          lower.startsWith('sent by')) {
        inSenderSection = true;
      } else if (lower.contains('paid to') ||
          lower.startsWith('to:') ||
          lower.startsWith('to ')) {
        inSenderSection = false;
      }
      if (inSenderSection) continue;
      if (lower.contains('utr') ||
          lower.contains('transaction id') ||
          lower.contains('ref no')) {
        continue;
      }

      final m = phonePattern.firstMatch(line);
      if (m != null) {
        return normalizePhone(m.group(1)!);
      }
    }

    // Fallback: extract embedded 10-digit Indian mobile inside UPI handle (e.g. 9876543210@ybl)
    if (upiId != null) {
      final handleMatch = RegExp(r'([6-9]\d{9})@').firstMatch(upiId);
      if (handleMatch != null) return handleMatch.group(1);
    }
    return null;
  }

  static String? _extractSenderName(List<String> lines) {
    final senderLabel = RegExp(
      r'^(?:paid\s+by|sent\s+by|debited\s+from|sender(?:\s+name)?|from)\s*[:\-]?\s*(.*)$',
      caseSensitive: false,
    );

    for (var i = 0; i < lines.length; i++) {
      final m = senderLabel.firstMatch(lines[i]);
      if (m == null) continue;

      final inline = _cleanSenderCandidate(m.group(1)!);
      if (inline != null && !_looksLikeBankLine(inline)) {
        return inline;
      }
      for (var j = i + 1; j < min(i + 3, lines.length); j++) {
        final next = _cleanSenderCandidate(lines[j]);
        if (next != null && !_looksLikeBankLine(next)) {
          return next;
        }
      }
      // If only bank label (e.g. "State Bank of India - XX4321") existed, return it cleanly
      if (inline != null) return inline;
      if (i + 1 < lines.length) {
        final fallbackBank = _cleanSenderCandidate(lines[i + 1]);
        if (fallbackBank != null) return fallbackBank;
      }
    }
    return null;
  }

  static bool _looksLikeBankLine(String s) {
    final lower = s.toLowerCase();
    return lower.contains('bank') ||
        RegExp(r'\b[xX\*•]{2,}\d{4}\b').hasMatch(s) ||
        lower.contains('a/c');
  }

  static String? _cleanSenderCandidate(String raw) {
    final clean = raw
        .replaceAll(RegExp(r'^(?:name\s*[:\-]\s*)', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (clean.length < 2) return null;
    final lower = clean.toLowerCase();
    if (_nonPayeeLines.contains(lower)) return null;
    if (lower.startsWith('utr') ||
        lower.startsWith('upi ') ||
        lower.startsWith('transaction id')) {
      return null;
    }
    if (RegExp(r'^[₹Rs\.\d,\s]+$', caseSensitive: false).hasMatch(clean)) {
      return null;
    }
    return clean;
  }

  static String? _extractUtr(List<String> lines) {
    final primaryRegex = RegExp(
      r'(?:utr|upi\s*ref(?:\s*no\.?)?|upi\s*transaction\s*id)\s*[:\-]?\s*([A-Z0-9]{8,32})?',
      caseSensitive: false,
    );
    final secondaryRegex = RegExp(
      r'(?:google\s*transaction\s*id|transaction\s*id|txn\s*id|ref(?:erence)?\s*(?:no\.?|id)?)\s*[:\-]?\s*([A-Z0-9]{8,32})?',
      caseSensitive: false,
    );

    final primary = _findLabeledToken(lines, primaryRegex);
    if (primary != null) return primary;

    final secondary = _findLabeledToken(lines, secondaryRegex);
    if (secondary != null) return secondary;

    for (final line in lines) {
      final digitsMatch = RegExp(r'\b([3-9]\d{11})\b').firstMatch(line);
      if (digitsMatch != null) {
        return digitsMatch.group(1);
      }
    }
    return null;
  }

  static String? _findLabeledToken(List<String> lines, RegExp labelRegex) {
    for (var i = 0; i < lines.length; i++) {
      final m = labelRegex.firstMatch(lines[i]);
      if (m != null) {
        final inline = m.group(1);
        if (inline != null && _isValidUtrToken(inline)) {
          return inline.toUpperCase();
        }
        if (i + 1 < lines.length) {
          final nextToken = lines[i + 1].trim().split(RegExp(r'\s+')).first;
          if (_isValidUtrToken(nextToken)) {
            return nextToken.toUpperCase();
          }
        }
      }
    }
    return null;
  }

  static bool _isValidUtrToken(String token) {
    if (token.length < 8 || token.length > 32) return false;
    if (!RegExp(r'^[A-Za-z0-9]+$').hasMatch(token)) return false;
    return RegExp(r'\d').hasMatch(token);
  }

  static String? _extractPayeeAccountLast4(List<String> lines) {
    final preferred = RegExp(
      r'(?:credited\s*to|to\s*a\/c|recipient\s*a\/c|account\s*ending|beneficiary\s*a\/c).*?(?:x{2,}|\*{2,}|\.{2,}|•{2,}|\s)(\d{4})\b',
      caseSensitive: false,
    );
    for (final line in lines) {
      final m = preferred.firstMatch(line);
      if (m != null) return m.group(1);
    }

    final masked = RegExp(r'(?:[xX\*•\.]{2,}|ending\s+)(\d{4})\b');
    for (final line in lines) {
      final lower = line.toLowerCase();
      if (lower.contains('debited from') ||
          lower.contains('paid from') ||
          lower.startsWith('from')) {
        continue;
      }
      final m = masked.firstMatch(line);
      if (m != null) return m.group(1);
    }
    return null;
  }

  static String? _extractPayeeName(List<String> lines, {String? upiId}) {
    final inlineTo = RegExp(
      r'^(?:paid\s+to|sent\s+to|money\s+sent\s+to|transfer\s+to|paying\s+to|to)\s*[:\-]?\s*(.*)$',
      caseSensitive: false,
    );
    final bankingName = RegExp(
      r'^(?:banking\s+name|beneficiary\s+name|account\s+holder)\s*[:\-]?\s*(.*)$',
      caseSensitive: false,
    );

    for (var i = 0; i < lines.length; i++) {
      final bm = bankingName.firstMatch(lines[i]);
      if (bm != null) {
        final cand = _cleanNameCandidate(bm.group(1)!);
        if (cand != null) return cand;
        if (i + 1 < lines.length) {
          final nextCand = _cleanNameCandidate(lines[i + 1]);
          if (nextCand != null) return nextCand;
        }
      }
    }

    for (var i = 0; i < lines.length; i++) {
      final m = inlineTo.firstMatch(lines[i]);
      if (m != null) {
        final inlineVal = m.group(1)!.trim();
        if (inlineVal.isNotEmpty &&
            !inlineVal.toLowerCase().startsWith('upi') &&
            !RegExp(r'^[xX\*•\d]+$').hasMatch(inlineVal)) {
          final cleaned = _cleanNameCandidate(inlineVal);
          if (cleaned != null) return cleaned;
        }
        for (var j = i + 1; j < min(i + 4, lines.length); j++) {
          final cleaned = _cleanNameCandidate(lines[j]);
          if (cleaned != null) return cleaned;
        }
      }
    }

    if (upiId != null) {
      for (var i = 1; i < lines.length; i++) {
        if (lines[i].toLowerCase().contains(upiId)) {
          final cleaned = _cleanNameCandidate(lines[i - 1]);
          if (cleaned != null) return cleaned;
        }
      }
    }

    return null;
  }

  static String? _cleanNameCandidate(String raw) {
    var s = raw
        .replaceAll(RegExp(r'[₹Rs\.,\d]+(?:\.\d{1,2})?$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (s.length < 2) return null;
    if (s.contains('@')) return null;
    if (RegExp(r'^\+?\d[\d\s\-]{7,}$').hasMatch(s)) return null;
    if (RegExp(r'^[₹Rs\.\d,\s]+$', caseSensitive: false).hasMatch(s)) {
      return null;
    }
    final lower = s.toLowerCase();
    if (_nonPayeeLines.contains(lower)) return null;
    if (lower.startsWith('debited') ||
        lower.startsWith('credited') ||
        lower.startsWith('upi ') ||
        lower.startsWith('utr') ||
        lower.startsWith('transaction id') ||
        lower.startsWith('google transaction')) {
      return null;
    }
    return s;
  }

  static double? _extractAmount(List<String> lines) {
    final currencyRegex = RegExp(
      r'(?:₹|Rs\.?|INR)\s*([0-9]{1,3}(?:,[0-9]{2,3})+|[0-9]{1,7})(?:\.([0-9]{1,2}))?',
      caseSensitive: false,
    );

    final candidates = <double>[];
    for (final line in lines) {
      final lower = line.toLowerCase();
      if (lower.contains('balance') || lower.contains('limit')) continue;

      for (final m in currencyRegex.allMatches(line)) {
        final intPart = m.group(1)!.replaceAll(',', '');
        final decPart = m.group(2);
        final numStr = decPart != null ? '$intPart.$decPart' : intPart;
        final val = double.tryParse(numStr);
        if (val != null && val > 0 && val < 10000000) {
          candidates.add(val);
        }
      }
    }
    if (candidates.isNotEmpty) {
      return candidates.first;
    }

    final standaloneRegex = RegExp(
      r'^\s*([0-9]{1,3}(?:,[0-9]{2,3})+|[1-9][0-9]{1,5})(?:\.([0-9]{1,2}))?\s*$',
    );
    for (final line in lines) {
      final m = standaloneRegex.firstMatch(line);
      if (m != null) {
        final intPart = m.group(1)!.replaceAll(',', '');
        if (intPart.length == 4 &&
            int.tryParse(intPart) != null &&
            int.parse(intPart) >= 2020 &&
            int.parse(intPart) <= 2035) {
          continue;
        }
        final decPart = m.group(2);
        final val =
            double.tryParse(decPart != null ? '$intPart.$decPart' : intPart);
        if (val != null && val > 0 && val < 10000000) {
          return val;
        }
      }
    }
    return null;
  }

  static DateTime _extractDate(String text, DateTime clock) {
    final lower = text.toLowerCase();
    if (lower.contains('yesterday')) {
      final y = clock.subtract(const Duration(days: 1));
      return DateTime(y.year, y.month, y.day);
    }

    const months = {
      'jan': 1,
      'january': 1,
      'feb': 2,
      'february': 2,
      'mar': 3,
      'march': 3,
      'apr': 4,
      'april': 4,
      'may': 5,
      'jun': 6,
      'june': 6,
      'jul': 7,
      'july': 7,
      'aug': 8,
      'august': 8,
      'sep': 9,
      'sept': 9,
      'september': 9,
      'oct': 10,
      'october': 10,
      'nov': 11,
      'november': 11,
      'dec': 12,
      'december': 12,
    };

    final dmyText = RegExp(
      r'\b(\d{1,2})\s+([A-Za-z]{3,9}),?\s+(20\d{2})\b',
    ).firstMatch(text);
    if (dmyText != null) {
      final d = int.tryParse(dmyText.group(1)!);
      final m = months[dmyText.group(2)!.toLowerCase()];
      final y = int.tryParse(dmyText.group(3)!);
      if (d != null && m != null && y != null && d >= 1 && d <= 31) {
        return DateTime(y, m, d);
      }
    }

    final mdyText = RegExp(
      r'\b([A-Za-z]{3,9})\s+(\d{1,2}),?\s+(20\d{2})\b',
    ).firstMatch(text);
    if (mdyText != null) {
      final m = months[mdyText.group(1)!.toLowerCase()];
      final d = int.tryParse(mdyText.group(2)!);
      final y = int.tryParse(mdyText.group(3)!);
      if (d != null && m != null && y != null && d >= 1 && d <= 31) {
        return DateTime(y, m, d);
      }
    }

    final numericDmy =
        RegExp(r'\b(\d{1,2})[/\-](\d{1,2})[/\-](20\d{2})\b').firstMatch(text);
    if (numericDmy != null) {
      final d = int.tryParse(numericDmy.group(1)!);
      final m = int.tryParse(numericDmy.group(2)!);
      final y = int.tryParse(numericDmy.group(3)!);
      if (d != null &&
          m != null &&
          y != null &&
          m >= 1 &&
          m <= 12 &&
          d >= 1 &&
          d <= 31) {
        return DateTime(y, m, d);
      }
    }

    final iso = RegExp(r'\b(20\d{2})-(\d{2})-(\d{2})\b').firstMatch(text);
    if (iso != null) {
      final parsed = DateTime.tryParse(iso.group(0)!);
      if (parsed != null) return parsed;
    }

    return DateTime(clock.year, clock.month, clock.day);
  }

  static String? _extractTime(String text) {
    final m = RegExp(
      r'\b(\d{1,2}):(\d{2})\s*(am|pm)?\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (m == null) return null;
    var h = int.tryParse(m.group(1)!);
    final minVal = int.tryParse(m.group(2)!);
    final ampm = m.group(3)?.toLowerCase();
    if (h == null || minVal == null || h > 23 || minVal > 59) return null;
    if (ampm == 'pm' && h < 12) h += 12;
    if (ampm == 'am' && h == 12) h = 0;
    return '${h.toString().padLeft(2, '0')}:${minVal.toString().padLeft(2, '0')}:00';
  }

  static String normalizePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10 && digits.startsWith('91')) {
      digits = digits.substring(2);
    }
    if (digits.length > 10 && digits.startsWith('0')) {
      digits = digits.replaceFirst(RegExp(r'^0+'), '');
    }
    return digits;
  }

  static List<BeneficiaryMatchCandidate> rankBeneficiaries(
    List<BeneficiariesTableData> beneficiaries, {
    String? payeeName,
    String? upiId,
    String? accountLast4,
    String? mobileNumber,
    String? rawText,
  }) {
    final normalizedPayee = payeeName != null ? _normalizeName(payeeName) : '';
    final payeeTokens = _meaningfulTokens(normalizedPayee);
    final cleanUpi = upiId?.trim().toLowerCase() ?? '';
    final cleanLast4 = accountLast4?.trim() ?? '';
    final cleanPhone = mobileNumber != null ? normalizePhone(mobileNumber) : '';
    final lowerRaw = (rawText ?? '').toLowerCase();

    final scored = <BeneficiaryMatchCandidate>[];

    for (final b in beneficiaries) {
      int score = 0;
      String reason = '';

      if (cleanLast4.length == 4 && b.accountNumber.endsWith(cleanLast4)) {
        score = 98;
        reason = 'Account ending ••$cleanLast4';
      }

      if (cleanUpi.isNotEmpty &&
          b.upiId != null &&
          b.upiId!.trim().toLowerCase() == cleanUpi) {
        if (score < 96) {
          score = 96;
          reason = 'UPI ID match';
        } else {
          score = 100;
        }
      }

      if (cleanPhone.length >= 10 && b.phone != null && b.phone!.isNotEmpty) {
        final bp = normalizePhone(b.phone!);
        if (bp == cleanPhone && score < 95) {
          score = 95;
          reason = 'Mobile match';
        }
      }

      final normName = _normalizeName(b.beneficiaryName);
      final normNick = _normalizeName(b.nickName);

      if (normalizedPayee.isNotEmpty) {
        if (normalizedPayee == normName || normalizedPayee == normNick) {
          if (score < 92) {
            score = 92;
            reason = normalizedPayee == normNick
                ? 'Nick Name match'
                : 'Beneficiary Name match';
          } else {
            score = min(100, score + 2);
          }
        } else {
          final nameScore =
              _nameSimilarity(payeeTokens, normalizedPayee, normName, normNick);
          if (nameScore > score) {
            score = nameScore;
            reason = 'Name match';
          }
        }
      } else if (lowerRaw.isNotEmpty && score == 0) {
        if (normNick.length >= 5 && lowerRaw.contains(normNick)) {
          score = 80;
          reason = 'Nick Name in screenshot';
        } else if (normName.length >= 6 && lowerRaw.contains(normName)) {
          score = 80;
          reason = 'Name in screenshot';
        }
      }

      if (score >= 45) {
        scored.add(BeneficiaryMatchCandidate(
          beneficiary: b,
          score: score,
          reason: reason,
        ));
      }
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(6).toList();
  }

  static List<ContactMatchCandidate> rankContacts(
    List<ContactsTableData> contacts, {
    String? payeeName,
    String? upiId,
    String? mobileNumber,
    String? rawText,
  }) {
    if (contacts.isEmpty) return const [];
    final normalizedPayee = payeeName != null ? _normalizeName(payeeName) : '';
    final payeeTokens = _meaningfulTokens(normalizedPayee);
    final cleanUpi = upiId?.trim().toLowerCase() ?? '';
    final cleanPhone = mobileNumber != null ? normalizePhone(mobileNumber) : '';
    final lowerRaw = (rawText ?? '').toLowerCase();

    final scored = <ContactMatchCandidate>[];

    for (final c in contacts) {
      int score = 0;
      String reason = '';

      if (cleanPhone.length >= 10) {
        final p1 = normalizePhone(c.phone);
        final p2 = c.altPhone != null ? normalizePhone(c.altPhone!) : '';
        if (p1 == cleanPhone || (p2.isNotEmpty && p2 == cleanPhone)) {
          score = 96;
          reason = 'Mobile number match';
        }
      }

      if (cleanUpi.isNotEmpty &&
          c.upiId != null &&
          c.upiId!.trim().toLowerCase() == cleanUpi) {
        score = max(score, 96);
        if (reason.isEmpty) reason = 'UPI ID match';
      }

      final normContactName = _normalizeName(c.name);
      if (normalizedPayee.isNotEmpty && normContactName.isNotEmpty) {
        if (normalizedPayee == normContactName) {
          if (score < 90) {
            score = 90;
            reason = 'Contact name match';
          } else {
            score = min(100, score + 2);
          }
        } else {
          final sim = _nameSimilarity(
              payeeTokens, normalizedPayee, normContactName, '');
          if (sim > score) {
            score = sim;
            reason = 'Contact name fuzzy match';
          }
        }
      } else if (lowerRaw.isNotEmpty &&
          score == 0 &&
          normContactName.length >= 6 &&
          lowerRaw.contains(normContactName)) {
        score = 80;
        reason = 'Contact name in screenshot';
      }

      if (score >= 55) {
        scored.add(ContactMatchCandidate(
          contact: c,
          score: score,
          reason: reason,
        ));
      }
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(6).toList();
  }

  static String _normalizeName(String input) {
    final clean = input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && !_noiseWords.contains(w))
        .join(' ');
    return clean.trim();
  }

  static List<String> _meaningfulTokens(String normalized) =>
      normalized.split(' ').where((t) => t.length >= 2).toList();

  static int _nameSimilarity(
    List<String> queryTokens,
    String normQuery,
    String normName,
    String normNick,
  ) {
    if (queryTokens.isEmpty) return 0;

    int scoreTarget(String target) {
      if (target.isEmpty) return 0;
      if (normQuery.contains(target) && target.length >= 5) return 86;
      if (target.contains(normQuery) && normQuery.length >= 5) return 84;

      final targetTokens = _meaningfulTokens(target);
      if (targetTokens.isEmpty) return 0;

      int matchedTokens = 0;
      double fuzzySum = 0;
      for (final qt in queryTokens) {
        double bestTok = 0;
        for (final tt in targetTokens) {
          if (qt == tt) {
            bestTok = 1.0;
            break;
          }
          final sim = _levenshteinSimilarity(qt, tt);
          if (sim > bestTok) bestTok = sim;
        }
        if (bestTok >= 0.72) matchedTokens++;
        fuzzySum += bestTok;
      }

      if (matchedTokens == 0) return 0;
      final queryCoverage = matchedTokens / queryTokens.length;
      final targetCoverage = matchedTokens / targetTokens.length;
      final avgTokenQuality = fuzzySum / queryTokens.length;

      final combined = (avgTokenQuality * 0.55 +
              queryCoverage * 0.25 +
              targetCoverage * 0.20) *
          88;
      return combined.round();
    }

    return max(scoreTarget(normName), scoreTarget(normNick));
  }

  static double _levenshteinSimilarity(String a, String b) {
    if (a == b) return 1.0;
    final maxLen = max(a.length, b.length);
    if (maxLen == 0) return 1.0;
    final prev = List<int>.generate(b.length + 1, (i) => i);
    final curr = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        curr[j] = min(
          min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      for (var j = 0; j <= b.length; j++) {
        prev[j] = curr[j];
      }
    }

    return 1.0 - (prev[b.length] / maxLen);
  }
}
