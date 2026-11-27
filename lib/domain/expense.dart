enum ExpenseCategory {
  food('Ăn uống'),
  study('Học tập'),
  travel('Di chuyển'),
  gear('Thiết bị'),
  entertainment('Giải trí');

  const ExpenseCategory(this.label);
  final String label;
}

class Expense {
  const Expense({
    this.id,
    required this.merchant,
    required this.amount,
    required this.date,
    required this.category,
    this.receiptPath,
    this.rawText = '',
  });

  final int? id;
  final String merchant;
  final int amount;
  final DateTime date;
  final ExpenseCategory category;
  final String? receiptPath;
  final String rawText;

  Map<String, Object?> toMap() => {
        'id': id,
        'merchant': merchant,
        'amount': amount,
        'date': date.toIso8601String(),
        'category': category.name,
        'receipt_path': receiptPath,
        'raw_text': rawText,
      };

  factory Expense.fromMap(Map<String, Object?> map) => Expense(
        id: map['id'] as int,
        merchant: map['merchant'] as String,
        amount: map['amount'] as int,
        date: DateTime.parse(map['date'] as String),
        category: ExpenseCategory.values.byName(map['category'] as String),
        receiptPath: map['receipt_path'] as String?,
        rawText: (map['raw_text'] as String?) ?? '',
      );
}

