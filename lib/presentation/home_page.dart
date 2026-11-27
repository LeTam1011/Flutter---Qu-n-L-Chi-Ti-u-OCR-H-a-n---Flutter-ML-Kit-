import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/expense_database.dart';
import '../domain/expense.dart';
import 'camera_page.dart';
import 'widgets/dashboard_charts.dart';
import 'widgets/expense_tile.dart';

class HomePage extends StatefulWidget {
  const HomePage({required this.cameras, required this.database, super.key});
  final List<CameraDescription> cameras;
  final ExpenseDatabase database;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Expense>> _expenses;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _expenses = widget.database.all();

  Future<void> _scan() async {
    if (widget.cameras.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thiết bị không có camera khả dụng.')),
      );
      return;
    }
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CameraPage(
          camera: widget.cameras.first,
          database: widget.database,
        ),
      ),
    );
    if (saved == true && mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<Expense>>(
          future: _expenses,
          builder: (context, snapshot) {
            final expenses = snapshot.data ?? const <Expense>[];
            return RefreshIndicator(
              onRefresh: () async => setState(_reload),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                    sliver: SliverToBoxAdapter(child: _Header(onScan: _scan)),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(
                      child: DashboardCharts(expenses: expenses),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 10),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Giao dịch gần đây', style: Theme.of(context).textTheme.titleLarge),
                          Text('${expenses.length} khoản', style: const TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ),
                  ),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
                  else if (expenses.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyState(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      sliver: SliverList.builder(
                        itemCount: expenses.length,
                        itemBuilder: (context, index) => ExpenseTile(
                          expense: expenses[index],
                          onDelete: () async {
                            await widget.database.delete(expenses[index].id!);
                            setState(_reload);
                          },
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _scan,
        backgroundColor: AppTheme.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.document_scanner_outlined),
        label: const Text('Quét hóa đơn'),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onScan});
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: AppTheme.mint,
            child: Icon(Icons.account_balance_wallet_outlined, color: AppTheme.green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Xin chào!', style: Theme.of(context).textTheme.bodyMedium),
                Text('Expense Lens', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          IconButton.filledTonal(onPressed: onScan, icon: const Icon(Icons.camera_alt_outlined)),
        ],
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Chưa có giao dịch. Hãy quét hóa đơn đầu tiên!', textAlign: TextAlign.center),
        ),
      );
}
