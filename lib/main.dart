import 'package:flutter/material.dart';
<<<<<<< HEAD
import 'app.dart';

void main() {
  runApp(const InventoryApp());
=======
import 'screens/dashboard_page.dart';  //ghan 3taber rah dija gadito dashbord

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventory Manager',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: DashboardPage(),
      routes: {
        '/dashboard': (context) => DashboardPage(),
        
      },
    );
  }
>>>>>>> origin/dev
}
