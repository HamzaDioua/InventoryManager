import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../models/stock_movement.dart';
import '../../providers/inventory_provider.dart';
import '../movements/movement_history_page.dart';
import '../../widgets/qr_view_widget.dart';


class ProductDetailPage extends StatefulWidget {
  final Product product;

  const ProductDetailPage({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final id = widget.product.id;
      if (id != null) {
        await context.read<InventoryProvider>().refreshMovementsForProduct(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        final latest = widget.product.id == null
            ? widget.product
            : (provider.products.where((x) => x.id == widget.product.id).isNotEmpty
                ? provider.products.firstWhere((x) => x.id == widget.product.id)
                : widget.product);

        final isLow = latest.quantity <= latest.minQuantity;
        final movements = provider.movementsForProduct.where((m) => m.productId == latest.id).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Détails produit'),
            actions: [
              IconButton(
                tooltip: 'Rafraîchir',
                icon: const Icon(Icons.refresh),
                onPressed: () async {
                  if (latest.id != null) {
                    await provider.refreshMovementsForProduct(latest.id!);
                  }
                  await provider.refreshProducts();
                  await provider.refreshDashboard();
                },
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: ListView(
              children: [
                Text(latest.name, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text('Réf: ${latest.reference}'),
                Text('Catégorie: ${latest.category}'),
                const SizedBox(height: 10),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Stock: ${latest.quantity}', style: Theme.of(context).textTheme.titleMedium),
                        Text('Min: ${latest.minQuantity}', style: Theme.of(context).textTheme.titleMedium),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Prix: ${latest.price.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleMedium),
                        if (isLow)
                          const Text(
                            '⚠ Stock faible',
                            style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                FilledButton.icon(
                  onPressed: () {
                    if (latest.id == null) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MovementHistoryPage(
                          productId: latest.id!,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.history),
                  label: const Text('Historique des mouvements'),
                ),

                const SizedBox(height: 18),

                Text('Derniers mouvements', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),

                if (provider.loadingMovements && movements.isEmpty)
                  const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
                else if (movements.isEmpty)
                  const Text('Aucun mouvement pour ce produit.')
                else
                  ...movements.take(3).map((m) {
                    final isEntry = m.type == MovementType.inType;
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isEntry ? Colors.green : Colors.orange,
                          child: Icon(isEntry ? Icons.add : Icons.remove, color: Colors.white),
                        ),
                        title: Text('${isEntry ? 'Entrée' : 'Sortie'} • ${m.quantity}'),
                        subtitle: Text('${_formatDate(m.date)}${m.note.trim().isNotEmpty ? '\nNote: ${m.note}' : ''}'),
                        isThreeLine: m.note.trim().isNotEmpty,
                      ),
                    );
                  }),

                  const SizedBox(height: 16),
Text(
  "QR Code du produit",
  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
),
const SizedBox(height: 8),
QRViewWidget(
  data: widget.product.reference, // 🔥 QR basé sur la référence
  size: 160,
),

              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDate(String iso) {
    try {
      final d = DateTime.parse(iso);
      final day = d.day.toString().padLeft(2, '0');
      final month = d.month.toString().padLeft(2, '0');
      final hour = d.hour.toString().padLeft(2, '0');
      final minute = d.minute.toString().padLeft(2, '0');
      return '$day/$month $hour:$minute';
    } catch (_) {
      return iso;
    }
  }
}
