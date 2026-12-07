import 'package:flutter/material.dart';
import 'src/app.dart';
import 'src/services/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await openAppDatabase();
  runApp(App(database: database));
}
