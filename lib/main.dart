import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/expense_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cameras = await availableCameras();
  final database = ExpenseDatabase();
  await database.database;
  runApp(ExpenseLensApp(cameras: cameras, database: database));
}

