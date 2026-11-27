import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/expense.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({required this.expense, required this.onDelete, super.key});
  final Expense expense;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0);
    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(color: Colors.red.shade400, borderRadius: BorderRadius.circular(20)),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: expense.receiptPath != null && File(expense.receiptPath!).existsSync()
                ? Image.file(File(expense.receiptPath!), width: 48, height: 48, fit: BoxFit.cover)
                : Container(
                    width: 48,
                    height: 48,
                    color: Colors.green.shade50,
                    child: const Icon(Icons.receipt_long_outlined),
                  ),
          ),
          title: Text(expense.merchant, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('${expense.category.label} • ${DateFormat('dd/MM/yyyy').format(expense.date)}'),
          trailing: Text(
            '-${formatter.format(expense.amount)}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
        ),
      ),
    );
  }
}
