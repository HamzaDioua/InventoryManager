import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../models/stock_movement.dart';
import '../../providers/inventory_provider.dart';
import '../../widgets/qr_view_widget.dart';

class ScanResultPage extends StatelessWidget {
  final String scannedCode;
  final Product? product;

  const ScanResultPage({
    super.key,
    required this.scannedCode,
    this.product,
  });

  @override
  Widget build(BuildContext context) {
    if (product == null) {
      return _buildNotFound(context);
    }
    return _buildProductFound(context);
  }

  Widget _buildNotFound(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Produit introuvable'),
        backgroundColor: Colors.red,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search_off, size: 100, color: Colors.red),
              const SizedBox(height: 24),
              const Text(
                'Aucun produit trouvé',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text('Code scanné: $scannedCode', style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scanner à nouveau'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductFound(BuildContext context) {
    final prod = product!;
    final isLowStock = prod.quantity < prod.minQuantity;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Produit trouvé'),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: Colors.teal.shade50,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                children: [
                  Text(prod.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('Référence: ${prod.reference}', style: TextStyle(color: Colors.grey.shade700)),
                  const SizedBox(height: 16),

                  // ✅ QR = reference
                  QRViewWidget(data: prod.reference, size: 180),

                  const SizedBox(height: 8),
                  Text('Scannez ce QR pour retrouver le produit', style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _info('Stock actuel', '${prod.quantity} unités', Icons.inventory_2, isLowStock ? Colors.red : Colors.green),
                  const SizedBox(height: 12),
                  _info('Seuil minimum', '${prod.minQuantity}', Icons.warning_amber, Colors.orange),
                  const SizedBox(height: 12),
                  _info('Catégorie', prod.category, Icons.category, Colors.blue),
                  const SizedBox(height: 12),
                  _info('Prix unitaire', '${prod.price.toStringAsFixed(2)} DH', Icons.account_balance_wallet, Colors.teal),

                  if (isLowStock) ...[
                    const SizedBox(height: 12),
                    Card(
                      color: Colors.red.shade50,
                      child: const ListTile(
                        leading: Icon(Icons.warning, color: Colors.red),
                        title: Text('Stock faible', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                        subtitle: Text('Ce produit est sous le seuil minimum'),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _showMovementDialog(context, MovementType.inType),
                          icon: const Icon(Icons.add_circle),
                          label: const Text('Entrée Stock'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _showMovementDialog(context, MovementType.outType),
                          icon: const Icon(Icons.remove_circle),
                          label: const Text('Sortie Stock'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMovementDialog(BuildContext context, MovementType type) {
    final quantityController = TextEditingController();
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(type == MovementType.inType ? 'Ajouter une entrée' : 'Ajouter une sortie'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantité', prefixIcon: Icon(Icons.numbers)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: 'Note (optionnel)', prefixIcon: Icon(Icons.note)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final q = int.tryParse(quantityController.text.trim()) ?? 0;
              if (q <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Quantité invalide')));
                return;
              }

              try {
                await context.read<InventoryProvider>().applyMovement(
                      productId: product!.id!,
                      type: type,
                      quantity: q,
                      note: noteController.text.trim().isEmpty ? null : noteController.text.trim(),
                    );

                if (context.mounted) {
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(type == MovementType.inType ? 'Entrée ajoutée ✅' : 'Sortie ajoutée ✅'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: ${e.toString()}'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: type == MovementType.inType ? Colors.green : Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }
}
