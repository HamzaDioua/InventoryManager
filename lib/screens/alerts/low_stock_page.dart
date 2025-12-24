import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/inventory_provider.dart';
import '../products/product_detail_page.dart';

class LowStockPage extends StatelessWidget {
  const LowStockPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        final low = provider.lowStockProducts; // vient du refreshDashboard()

        return Scaffold(
          appBar: AppBar(
            title: const Text('Alertes • Stock faible'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => provider.refreshDashboard(),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: low.isEmpty
                ? const Center(child: Text('Aucune alerte 🎉'))
                : ListView.builder(
                    itemCount: low.length,
                    itemBuilder: (_, i) {
                      final p = low[i];
                      final deficit = (p.minQuantity - p.quantity);
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.warning_amber_rounded, color: Colors.red),
                          title: Text(p.name),
                          subtitle: Text('Réf: ${p.reference} • ${p.category}'),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Stock: ${p.quantity} / ${p.minQuantity}'),
                              Text('Manque: ${deficit > 0 ? deficit : 0}'),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ProductDetailPage(product: p)),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
