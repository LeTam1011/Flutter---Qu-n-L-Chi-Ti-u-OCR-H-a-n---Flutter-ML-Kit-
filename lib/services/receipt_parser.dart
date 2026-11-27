class ParsedReceipt {
  const ParsedReceipt({
    required this.merchant,
    required this.amount,
    required this.date,
    required this.confidence,
  });

  final String merchant;
  final int amount;
  final DateTime date;
  final double confidence;
}

class ReceiptParser {
  static final _datePatterns = <RegExp>[
    RegExp(r'\b(\d{1,2})[\/-](\d{1,2})[\/-](\d{2,4})\b'),
    RegExp(r'\b(\d{4})[\/-](\d{1,2})[\/-](\d{1,2})\b'),
  ];
  static final _money = RegExp(
    r'(\d{1,3}(?:[.,\s]\d{3})+|\d{4,9})(?:\s*)(?:vnd|vnđ|đ|d)?',
    caseSensitive: false,
  );
  static final _totalWords = RegExp(
    r'(tổng\s*(?:cộng|tiền)?|thành\s*tiền|total|amount\s*due|grand\s*total|phải\s*trả)',
    caseSensitive: false,
  );
  static final _noise = RegExp(
    r'(hóa\s*đơn|hoa\s*don|receipt|invoice|tax|mã\s*số|mst|tel|địa\s*chỉ|dia\s*chi|cảm\s*ơn)',
    caseSensitive: false,
  );

  ParsedReceipt parse(String text, {DateTime? now}) {
    final lines = text
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final merchant = _merchant(lines);
    final amount = _amount(lines);
    final date = _date(text) ?? now ?? DateTime.now();
    final score = <bool>[merchant.isNotEmpty, amount > 0, _date(text) != null]
            .where((value) => value)
            .length /
        3;
    return ParsedReceipt(
      merchant: merchant.isEmpty ? 'Chưa xác định' : merchant,
      amount: amount,
      date: date,
      confidence: score,
    );
  }

  String _merchant(List<String> lines) {
    for (final line in lines.take(8)) {
      final letters = RegExp(r'[A-Za-zÀ-ỹ]').allMatches(line).length;
      if (letters >= 4 && !_noise.hasMatch(line) && !_totalWords.hasMatch(line)) {
        return line.replaceAll(RegExp(r'\s+'), ' ');
      }
    }
    return '';
  }

  int _amount(List<String> lines) {
    final ranked = <({int value, int score})>[];
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      for (final match in _money.allMatches(line)) {
        final value = _normalizeMoney(match.group(1)!);
        if (value < 1000) continue;
        var score = _totalWords.hasMatch(line) ? 100 : 0;
        if (i > 0 && _totalWords.hasMatch(lines[i - 1])) score += 70;
        if (RegExp(r'(vnd|vnđ|đ)', caseSensitive: false).hasMatch(line)) {
          score += 10;
        }
        ranked.add((value: value, score: score));
      }
    }
    if (ranked.isEmpty) return 0;
    ranked.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      return byScore != 0 ? byScore : b.value.compareTo(a.value);
    });
    return ranked.first.value;
  }

  int _normalizeMoney(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    return int.tryParse(digits) ?? 0;
  }

  DateTime? _date(String text) {
    for (var patternIndex = 0; patternIndex < _datePatterns.length; patternIndex++) {
      final match = _datePatterns[patternIndex].firstMatch(text);
      if (match == null) continue;
      var day = int.parse(match.group(1)!);
      final month = int.parse(match.group(2)!);
      var year = int.parse(match.group(3)!);
      if (patternIndex == 1) {
        final originalYear = day;
        day = year;
        year = originalYear;
      }
      if (year < 100) year += 2000;
      final candidate = DateTime(year, month, day);
      if (candidate.year == year && candidate.month == month && candidate.day == day) {
        return candidate;
      }
    }
    return null;
  }
}

