import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'data/expense_database.dart';
import 'presentation/home_page.dart';

class ExpenseLensApp extends StatelessWidget {
  const ExpenseLensApp({
    required this.cameras,
    required this.database,
    super.key,
  });

  final List<CameraDescription> cameras;
  final ExpenseDatabase database;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Lens',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: HomePage(cameras: cameras, database: database),
    );
  }
}

