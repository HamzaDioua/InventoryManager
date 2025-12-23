import 'package:flutter/material.dart';

import '../movements/movement_history_page.dart';
import '../movements/ui_movement.dart';
import 'ui_product.dart';

class ProductDetailPage extends StatelessWidget {
  final UiProduct product;
  final List<UiMovement> movements; // fake data

  const ProductDetailPage({
    super.key,
    required this.product,
    this.movements = const [],
  });

  @override
  Widget build(BuildContext context) {
    final isLow = product.quantity < product.minQuantity;

    return Scaffold(
      appBar: AppBar(title: const Text('Détail produit')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text('Réf: ${product.reference}'),
            Text('Catégorie: ${product.category}'),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Stock: ${product.quantity}', style: Theme.of(context).textTheme.titleMedium),
                    Text('Min: ${product.minQuantity}', style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
            ),

            if (isLow) ...[
              const SizedBox(height: 8),
              const ListTile(
                leading: Icon(Icons.warning_amber_rounded),
                title: Text('Alerte stock faible'),
                subtitle: Text('Stock en dessous du minimum'),
              ),
            ],

            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Prix: ${product.price} DH'),
              ),
            ),

            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('QR Code'),
                    content: Text('QR du produit: ${product.reference}\n(Membre C va l’implémenter)'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.qr_code),
              label: const Text('Voir QR'),
            ),

            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Entrée (UI) - mouvements seront branchés après')),
                      );
                    },
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Entrée'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sortie (UI) - mouvements seront branchés après')),
                      );
                    },
                    icon: const Icon(Icons.remove_circle_outline),
                    label: const Text('Sortie'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => MovementHistoryPage(
                      productName: product.name,
                      movements: movements,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.history),
              label: const Text('Historique des mouvements'),
            ),
          ],
        ),
      ),
    );
  }
}
