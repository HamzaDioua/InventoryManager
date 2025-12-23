import 'package:flutter/material.dart';
import '../products/ui_product.dart';

class LowStockPage extends StatelessWidget {
  final List<UiProduct> products;
  final void Function(UiProduct p) onOpenProduct;

  const LowStockPage({
    super.key,
    required this.products,
    required this.onOpenProduct,
  });

  @override
  Widget build(BuildContext context) {
    final low = products
        .where((p) => p.quantity < p.minQuantity)
        .toList()
      ..sort((a, b) {
        final da = a.minQuantity - a.quantity;
        final db = b.minQuantity - b.quantity;
        return db.compareTo(da); // plus critique en premier
      });

    return Scaffold(
      appBar: AppBar(title: const Text('Alertes stock faible')),
      body: low.isEmpty
          ? const Center(child: Text('Aucune alerte 🎉'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: low.length,
              itemBuilder: (_, i) {
                final p = low[i];
                final deficit = p.minQuantity - p.quantity;

                return Card(
                  child: ListTile(
                    onTap: () => onOpenProduct(p),
                    leading: const Icon(Icons.warning_amber_rounded),
                    title: Text(p.name),
                    subtitle: Text('${p.reference} • ${p.category}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Stock: ${p.quantity} / ${p.minQuantity}'),
                        Text('Manque: $deficit'),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
