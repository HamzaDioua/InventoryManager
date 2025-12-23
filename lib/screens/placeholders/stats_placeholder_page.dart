import 'package:flutter/material.dart';

class StatsPlaceholderPage extends StatelessWidget {
  const StatsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      appBar: AppBar(title: Text('Statistiques')),
      body: Center(child: Text('Stats (Membre C)')),
    );
  }
}
