import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/inventory_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/product_tile.dart';
import '../alerts/low_stock_page.dart';
import 'product_detail_page.dart';
import 'product_form_page.dart';

class ProductsListPage extends StatefulWidget {
  const ProductsListPage({super.key});

  @override
  State<ProductsListPage> createState() => _ProductsListPageState();
}

class _ProductsListPageState extends State<ProductsListPage> {
  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'Toutes';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final p = context.read<InventoryProvider>();
      await p.refreshProducts();
      await p.refreshDashboard();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _applyFilters() async {
    final provider = context.read<InventoryProvider>();
    final q = _searchCtrl.text.trim();
    final cat = (_selectedCategory == 'Toutes') ? null : _selectedCategory;

    if (q.isEmpty && cat == null) {
      await provider.refreshProducts();
    } else {
      await provider.search(q, category: cat);
    }
  }

  Future<void> _openAdd() async {
    final created = await Navigator.push<Product>(
      context,
      MaterialPageRoute(builder: (_) => const ProductFormPage()),
    );

    if (created == null) return;

    await context.read<InventoryProvider>().addProduct(created);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produit ajouté ✅')),
    );
  }

  Future<void> _openEdit(Product product) async {
    final updated = await Navigator.push<Product>(
      context,
      MaterialPageRoute(builder: (_) => ProductFormPage(existing: product)),
    );

    if (updated == null) return;

    await context.read<InventoryProvider>().updateProduct(updated);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produit modifié ✅')),
    );
  }

  void _openDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailPage(product: product)),
    );
  }

  Future<void> _deleteProduct(Product product) async {
    if (product.id == null) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer'),
        content: Text('Supprimer "${product.name}" ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );

    if (ok != true) return;

    await context.read<InventoryProvider>().deleteProduct(product.id!);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produit supprimé ✅')),
    );
  }

  Future<void> _showExportDialog(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exporter les données'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.inventory_2, color: Colors.blue),
              title: const Text('Inventaire complet'),
              subtitle: const Text('Export de tous les produits'),
              onTap: () async {
                Navigator.pop(context);
                await _exportInventory();
              },
            ),
            ListTile(
              leading: const Icon(Icons.assessment, color: Colors.green),
              title: const Text('Rapport complet'),
              subtitle: const Text('Inventaire + statistiques'),
              onTap: () async {
                Navigator.pop(context);
                await _exportCompleteReport();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportInventory() async {
    try {
      await context.read<InventoryProvider>().exportInventoryToCSV();
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Inventaire exporté avec succès ! 📄'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'export: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _exportCompleteReport() async {
    try {
      await context.read<InventoryProvider>().exportCompleteReport();
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rapport complet exporté avec succès ! 📊'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'export: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        final categories = ['Toutes', ...provider.categories];
        final list = provider.products;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Produits'),
            actions: [
              IconButton(
                tooltip: 'Exporter en CSV',
                icon: const Icon(Icons.file_download),
                onPressed: () => _showExportDialog(context),
              ),
              IconButton(
                tooltip: 'Alertes stock faible',
                icon: const Icon(Icons.warning_amber_rounded),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LowStockPage()),
                  );
                },
              ),
              IconButton(
                tooltip: 'Rafraîchir',
                icon: const Icon(Icons.refresh),
                onPressed: () async {
                  await provider.refreshProducts();
                  await provider.refreshDashboard();
                },
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _openAdd,
            child: const Icon(Icons.add),
          ),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Rechercher (nom ou référence)',
                  ),
                  onChanged: (_) => _applyFilters(),
                ),
                const SizedBox(height: 10),

                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final cat = categories[i];
                      final selected = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) async {
                          setState(() => _selectedCategory = cat);
                          await _applyFilters();
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(height: 10),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await provider.refreshProducts();
                      await provider.refreshDashboard();
                    },
                    child: provider.loadingProducts
                        ? const Center(child: CircularProgressIndicator())
                        : list.isEmpty
                            ? const EmptyState(
                                title: 'Aucun produit',
                                subtitle: 'Ajoute un produit pour commencer.',
                              )
                            : ListView.builder(
                                itemCount: list.length,
                                itemBuilder: (_, idx) {
                                  final p = list[idx];
                                  return ProductTile(
                                    product: p,
                                    onTap: () => _openDetail(p),
                                    onEdit: () => _openEdit(p),
                                    onDelete: () => _deleteProduct(p),
                                  );
                                },
                              ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
