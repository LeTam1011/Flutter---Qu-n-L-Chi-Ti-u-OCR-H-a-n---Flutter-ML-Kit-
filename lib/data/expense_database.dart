import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../domain/expense.dart';

class ExpenseDatabase {
  Database? _instance;

  Future<Database> get database async => _instance ??= await _open();

  Future<Database> _open() async {
    final root = await getDatabasesPath();
    return openDatabase(
      p.join(root, 'expense_lens.db'),
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE expenses(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          merchant TEXT NOT NULL,
          amount INTEGER NOT NULL,
          date TEXT NOT NULL,
          category TEXT NOT NULL,
          receipt_path TEXT,
          raw_text TEXT NOT NULL DEFAULT ''
        )
      '''),
    );
  }

  Future<List<Expense>> all() async {
    final db = await database;
    final rows = await db.query('expenses', orderBy: 'date DESC, id DESC');
    return rows.map(Expense.fromMap).toList();
  }

  Future<int> insert(Expense expense) async {
    final db = await database;
    final data = expense.toMap()..remove('id');
    return db.insert('expenses', data);
  }

  Future<void> delete(int id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}

