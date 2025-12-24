import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/inventory_provider.dart';
import 'screens/home_shell.dart';

class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => InventoryProvider()..init(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Inventory Manager',
        theme: ThemeData(useMaterial3: true),
        home: const HomeShell(),
      ),
    );
  }
}
