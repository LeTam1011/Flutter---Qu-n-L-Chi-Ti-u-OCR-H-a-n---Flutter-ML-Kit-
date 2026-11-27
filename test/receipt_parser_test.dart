import 'package:expense_lens/services/receipt_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final parser = ReceiptParser();

  test('parses Vietnamese receipt with dotted currency', () {
    const text = '''
CO.OPMART LY THUONG KIET
Ngay: 21/11/2026
Sua tuoi 45.000
Banh mi 25.000
TONG CONG 70.000 đ
''';
    final result = parser.parse(text);
    expect(result.merchant, 'CO.OPMART LY THUONG KIET');
    expect(result.amount, 70000);
    expect(result.date, DateTime(2026, 11, 21));
  });

  test('prefers labelled total over a larger unrelated number', () {
    const text = '''
HIGHLANDS COFFEE
MST 0312345678
2026-10-09
Grand Total: 150,000 VND
''';
    final result = parser.parse(text);
    expect(result.merchant, 'HIGHLANDS COFFEE');
    expect(result.amount, 150000);
    expect(result.date, DateTime(2026, 10, 9));
  });

  test('falls back safely when OCR has no structured fields', () {
    final now = DateTime(2026, 1, 2);
    final result = parser.parse('***', now: now);
    expect(result.merchant, 'Chưa xác định');
    expect(result.amount, 0);
    expect(result.date, now);
  });
}

