import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/inventory_provider.dart';
import '../../widgets/dashboard_card.dart';
import '../scan/scan_qr_page.dart';
import '../stats/stats_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        final isLoading = provider.loadingDashboard && provider.totalProducts == 0;
        final hasError = provider.lastError != null && provider.lastError!.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Tableau de Bord'),
            backgroundColor: Colors.teal,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Rafraîchir',
                onPressed: () => provider.refreshDashboard(),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScanQRPage()),
              );
            },
            backgroundColor: Colors.teal,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Scanner'),
          ),
          body: _buildBody(context, provider, isLoading, hasError),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    InventoryProvider provider,
    bool isLoading,
    bool hasError,
  ) {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.teal),
            SizedBox(height: 16),
            Text('Chargement du tableau de bord...'),
          ],
        ),
      );
    }

    if (hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 80, color: Colors.red),
              const SizedBox(height: 12),
              const Text(
                'Erreur de chargement',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(provider.lastError ?? 'Erreur inconnue'),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => provider.refreshDashboard(),
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await provider.refreshDashboard();
        await provider.refreshProducts();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatsCards(context, provider),
            const SizedBox(height: 24),
            _buildRecentMovements(context, provider),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context, InventoryProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Vue d\'ensemble',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: DashboardCard(
                title: 'Total Produits',
                value: provider.totalProducts.toString(),
                icon: Icons.inventory_2,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildAlertCard(context, provider),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DashboardCard(
            title: 'Valeur Totale Stock',
          value: '${provider.totalStockValue.toStringAsFixed(2)} DH',
          icon: Icons.account_balance_wallet,
         color: Colors.green,
        fullWidth: true,
      ),

      ],
    );
  }

  Widget _buildAlertCard(BuildContext context, InventoryProvider provider) {
    final alertCount = provider.alertCount;

    return Stack(
      children: [
        DashboardCard(
          title: 'Alertes',
          value: alertCount.toString(),
          icon: Icons.warning,
          color: alertCount > 0 ? Colors.red : Colors.green,
          onTap: () {
            // Pour l’instant : pas de route /alerts (B doit connecter la page alertes à SQLite)
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Alertes (stock faible) : $alertCount'),
              ),
            );
          },
        ),
        if (alertCount > 0)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Text(
                alertCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRecentMovements(BuildContext context, InventoryProvider provider) {
    final movements = provider.recentMovements;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Derniers mouvements',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StatsPage()),
                );
              },
              child: const Text('Voir tout'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (movements.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text('Aucun mouvement récent', style: TextStyle(color: Colors.grey.shade600)),
                    const SizedBox(height: 8),
                    Text('Scannez un produit pour commencer', style: TextStyle(color: Colors.grey.shade500)),
                  ],
                ),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: movements.length,
            itemBuilder: (context, index) {
              final movement = movements[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: movement.isEntry ? Colors.green : Colors.orange,
                    child: Icon(movement.isEntry ? Icons.add : Icons.remove, color: Colors.white),
                  ),
                  title: Text(movement.productName),
                  subtitle: Text(
                    '${movement.isEntry ? 'Entrée' : 'Sortie'} - ${movement.quantity} unités\n${movement.note}',
                  ),
                  trailing: Text(_formatDate(movement.date), style: const TextStyle(fontSize: 12)),
                  isThreeLine: movement.note.isNotEmpty,
                ),
              );
            },
          ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month $hour:$minute';
  }
}
