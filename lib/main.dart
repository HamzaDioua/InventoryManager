import 'package:flutter/material.dart';
import 'services/db_service.dart'; // Assurez-vous que le chemin d'import est correct

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Vérifier la base de données et les tables au lancement de l'application
  await testDatabase();

  runApp(MyApp());
}

Future<void> testDatabase() async {
  final dbService = DBService();

  // Récupérer la base de données
  var db = await dbService.database;

  // Vérifier si les tables existent (afficher les tables dans la base de données)
  var tables = await db.rawQuery('SELECT name FROM sqlite_master WHERE type="table"');
  print('Tables dans la base de données :');
  tables.forEach((table) {
    print(table['name']);
  });
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventory Manager',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: Scaffold(
        appBar: AppBar(title: Text("Inventory Manager")),
        body: Center(child: Text('Base de données vérifiée !')),
      ),
    );
  }
}
