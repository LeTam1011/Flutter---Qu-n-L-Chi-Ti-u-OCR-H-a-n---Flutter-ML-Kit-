import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/app_theme.dart';
import '../../domain/expense.dart';

const _categoryColors = <ExpenseCategory, Color>{
  ExpenseCategory.food: Color(0xFF1B7F5C),
  ExpenseCategory.study: Color(0xFFF2B84B),
  ExpenseCategory.travel: Color(0xFF4E79A7),
  ExpenseCategory.gear: Color(0xFF9B72CF),
  ExpenseCategory.entertainment: Color(0xFFF08A5D),
};

class DashboardCharts extends StatefulWidget {
  const DashboardCharts({required this.expenses, super.key});
  final List<Expense> expenses;

  @override
  State<DashboardCharts> createState() => _DashboardChartsState();
}

class _DashboardChartsState extends State<DashboardCharts>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..forward();
  }

  @override
  void didUpdateWidget(covariant DashboardCharts oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expenses.length != widget.expenses.length) {
      _animation.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final byCategory = {for (final category in ExpenseCategory.values) category: 0};
    for (final expense in widget.expenses) {
      byCategory[expense.category] = byCategory[expense.category]! + expense.amount;
    }
    final week = List<int>.filled(7, 0);
    final today = DateUtils.dateOnly(DateTime.now());
    final monday = today.subtract(Duration(days: today.weekday - 1));
    for (final expense in widget.expenses) {
      final day = DateUtils.dateOnly(expense.date);
      final offset = day.difference(monday).inDays;
      if (offset >= 0 && offset < 7) week[offset] += expense.amount;
    }
    final total = widget.expenses.fold<int>(0, (sum, item) => sum + item.amount);
    final currency = NumberFormat.compactCurrency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0);

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tổng chi tiêu', style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 4),
                Text(
                  NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0).format(total),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    SizedBox(
                      width: 132,
                      height: 132,
                      child: AnimatedBuilder(
                        animation: CurvedAnimation(parent: _animation, curve: Curves.easeOutCubic),
                        builder: (context, _) => CustomPaint(
                          painter: DonutChartPainter(
                            values: byCategory,
                            progress: _animation.value,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        children: ExpenseCategory.values.map((category) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: _categoryColors[category],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(category.label, style: const TextStyle(fontSize: 12))),
                                Text(currency.format(byCategory[category]), style: const TextStyle(fontSize: 11)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tuần này', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: AnimatedBuilder(
                    animation: _animation,
                    builder: (_, __) => CustomPaint(
                      painter: WeeklyBarPainter(values: week, progress: _animation.value),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class DonutChartPainter extends CustomPainter {
  DonutChartPainter({required this.values, required this.progress});
  final Map<ExpenseCategory, int> values;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 10;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;
    final total = values.values.fold<int>(0, (sum, value) => sum + value);
    if (total == 0) {
      paint.color = Colors.black12;
      canvas.drawArc(rect, 0, math.pi * 2, false, paint);
      return;
    }
    var start = -math.pi / 2;
    for (final entry in values.entries) {
      if (entry.value == 0) continue;
      final sweep = entry.value / total * math.pi * 2 * progress;
      paint.color = _categoryColors[entry.key]!;
      canvas.drawArc(rect, start, math.max(0.0, sweep - 0.04), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant DonutChartPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.values != values;
}

class WeeklyBarPainter extends CustomPainter {
  WeeklyBarPainter({required this.values, required this.progress});
  final List<int> values;
  final double progress;
  static const labels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  @override
  void paint(Canvas canvas, Size size) {
    final maximum = values.fold<int>(1, (a, b) => math.max(a, b));
    final chartHeight = size.height - 28;
    final slot = size.width / values.length;
    final gridPaint = Paint()..color = Colors.black.withValues(alpha: 0.06);
    for (var i = 0; i < 4; i++) {
      final y = chartHeight * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i < values.length; i++) {
      final height = values[i] / maximum * (chartHeight - 8) * progress;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(i * slot + slot * 0.23, chartHeight - height, slot * 0.54, height),
        const Radius.circular(7),
      );
      canvas.drawRRect(rect, Paint()..color = i == DateTime.now().weekday - 1 ? AppTheme.orange : AppTheme.green);
      textPainter.text = TextSpan(
        text: labels[i],
        style: const TextStyle(fontSize: 11, color: Colors.black54),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(i * slot + (slot - textPainter.width) / 2, chartHeight + 8));
    }
  }

  @override
  bool shouldRepaint(covariant WeeklyBarPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.values != values;
}

