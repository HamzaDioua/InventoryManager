import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/test_provider.dart';
import '../../widgets/qr_view_widget.dart';

class LowStockPage extends StatelessWidget {
  const LowStockPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertes Stock Faible'),
        backgroundColor: Colors.red,
      ),
      body: Consumer<TestInventoryProvider>(
        builder: (context, provider, child) {
          final lowStockProducts = provider.lowStockProducts;

          if (lowStockProducts.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: lowStockProducts.length,
            itemBuilder: (context, index) {
              final product = lowStockProducts[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 4,
                child: ExpansionTile(
                  leading: Icon(
                    Icons.warning,
                    color: Colors.red.shade700,
                    size: 32,
                  ),
                  title: Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('Réf: ${product.reference}'),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.inventory, size: 16, color: Colors.red.shade700),
                          const SizedBox(width: 4),
                          Text(
                            'Stock: ${product.quantity} / Min: ${product.minQuantity}',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // QR Code
                          Center(
                            child: QRViewWidget(
                              data: product.qrCodeData,
                              size: 150,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Informations détaillées
                          _buildInfoRow('Catégorie', product.category, Icons.category),
                          const SizedBox(height: 8),
                          _buildInfoRow('Prix unitaire', '${product.price.toStringAsFixed(2)} €', Icons.euro),
                          const SizedBox(height: 8),
                          _buildInfoRow('Valeur stock', '${product.totalValue.toStringAsFixed(2)} €', Icons.attach_money),
                          
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 8),
                          
                          // Actions
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    _showQuickEntryDialog(context, product.id!, provider);
                                  },
                                  icon: const Icon(Icons.add_circle),
                                  label: const Text('Entrée Rapide'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Navigation vers fiche produit'),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.info_outline),
                                  label: const Text('Voir Fiche'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.teal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 100,
            color: Colors.green.shade300,
          ),
          const SizedBox(height: 24),
          const Text(
            'Aucune alerte',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tous les produits ont un stock suffisant',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  void _showQuickEntryDialog(BuildContext context, int productId, TestInventoryProvider provider) {
    final quantityController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Entrée Rapide'),
        content: TextField(
          controller: quantityController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Quantité à ajouter',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.add),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              final quantity = int.tryParse(quantityController.text);
              if (quantity == null || quantity <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Quantité invalide')),
                );
                return;
              }

              provider.addMovement(
                productId: productId,
                type: 'in',
                quantity: quantity,
                note: 'Réapprovisionnement suite à alerte',
              );

              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Entrée de $quantity unités enregistrée'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }
}