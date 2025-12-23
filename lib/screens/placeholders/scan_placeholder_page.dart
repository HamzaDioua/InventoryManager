import 'package:flutter/material.dart';

class ScanPlaceholderPage extends StatelessWidget {
  const ScanPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      appBar: AppBar(title: Text('Scan QR')),
      body: Center(child: Text('Scan QR (Membre C)')),
    );
  }
}
