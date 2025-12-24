// lib/db_check_test.dart
import 'services/db_service.dart';
import 'package:flutter/widgets.dart'; 

Future<void> checkDatabase() async {
  final dbService = DBService();
  var db = await dbService.database;
  var tables = await db.rawQuery('SELECT name FROM sqlite_master WHERE type="table"');
  print('Tables dans la base de données :');
  tables.forEach((table) {
    print(table['name']);
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await checkDatabase();
}
