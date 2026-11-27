import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_theme.dart';
import '../data/expense_database.dart';
import '../domain/expense.dart';
import '../services/receipt_parser.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({
    required this.parsed,
    required this.rawText,
    required this.imagePath,
    required this.database,
    super.key,
  });

  final ParsedReceipt parsed;
  final String rawText;
  final String imagePath;
  final ExpenseDatabase database;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _merchant;
  late final TextEditingController _amount;
  late DateTime _date;
  ExpenseCategory _category = ExpenseCategory.food;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _merchant = TextEditingController(text: widget.parsed.merchant);
    _amount = TextEditingController(text: widget.parsed.amount == 0 ? '' : '${widget.parsed.amount}');
    _date = widget.parsed.date;
  }

  @override
  void dispose() {
    _merchant.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await widget.database.insert(
      Expense(
        merchant: _merchant.text.trim(),
        amount: int.parse(_amount.text.replaceAll(RegExp(r'\D'), '')),
        date: _date,
        category: _category,
        receiptPath: widget.imagePath,
        rawText: widget.rawText,
      ),
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final confidence = (widget.parsed.confidence * 100).round();
    return Scaffold(
      appBar: AppBar(title: const Text('Kiểm tra kết quả')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.file(File(widget.imagePath), height: 180, fit: BoxFit.cover),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppTheme.green),
                const SizedBox(width: 8),
                Text('Độ tin cậy OCR: $confidence%'),
                const Spacer(),
                const Text('Có thể chỉnh sửa', style: TextStyle(color: Colors.black54)),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _merchant,
              decoration: const InputDecoration(labelText: 'Cửa hàng', prefixIcon: Icon(Icons.storefront_outlined)),
              validator: (value) => value == null || value.trim().isEmpty ? 'Nhập tên cửa hàng' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Tổng tiền (VND)', prefixIcon: Icon(Icons.payments_outlined)),
              validator: (value) {
                final amount = int.tryParse((value ?? '').replaceAll(RegExp(r'\D'), '')) ?? 0;
                return amount <= 0 ? 'Nhập số tiền hợp lệ' : null;
              },
            ),
            const SizedBox(height: 14),
            ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Ngày giao dịch'),
              subtitle: Text(DateFormat('dd/MM/yyyy').format(_date)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now().add(const Duration(days: 1)),
                );
                if (picked != null) setState(() => _date = picked);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<ExpenseCategory>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Danh mục', prefixIcon: Icon(Icons.category_outlined)),
              items: ExpenseCategory.values
                  .map((value) => DropdownMenuItem(value: value, child: Text(value.label)))
                  .toList(),
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 22),
            ExpansionTile(
              title: const Text('Văn bản OCR gốc'),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText(widget.rawText.isEmpty ? 'Không nhận dạng được văn bản.' : widget.rawText),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.check),
              label: const Text('Lưu giao dịch'),
            ),
          ],
        ),
      ),
    );
  }
}

