import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';
import '../../widgets/product_tile.dart';
import '../alerts/low_stock_page.dart';
import '../movements/ui_movement.dart';
import 'product_detail_page.dart';
import 'product_form_page.dart';
import 'ui_product.dart';

class ProductsListPage extends StatefulWidget {
  const ProductsListPage({super.key});

  @override
  State<ProductsListPage> createState() => _ProductsListPageState();
}

class _ProductsListPageState extends State<ProductsListPage> {
  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'Toutes';

  final List<UiProduct> _products = [
    const UiProduct(
      id: 1,
      name: 'Smartphone Android',
      reference: 'REF-001',
      category: 'Électronique',
      quantity: 5,
      minQuantity: 3,
      price: 3500,
    ),
    const UiProduct(
      id: 2,
      name: 'Laptop Pro',
      reference: 'REF-002',
      category: 'Électronique',
      quantity: 2,
      minQuantity: 4,
      price: 8400,
    ),
    const UiProduct(
      id: 3,
      name: 'Clavier',
      reference: 'REF-003',
      category: 'Accessoires',
      quantity: 12,
      minQuantity: 5,
      price: 250,
    ),
  ];

  late final Map<int, List<UiMovement>> _movementsByProductId = {
    1: [
      UiMovement(
        id: 1,
        productId: 1,
        type: UiMovementType.input,
        quantity: 10,
        date: DateTime.now().subtract(const Duration(days: 3)),
        note: 'Réception fournisseur',
      ),
      UiMovement(
        id: 2,
        productId: 1,
        type: UiMovementType.output,
        quantity: 3,
        date: DateTime.now().subtract(const Duration(days: 1)),
        note: 'Vente',
      ),
    ],
    2: [
      UiMovement(
        id: 3,
        productId: 2,
        type: UiMovementType.output,
        quantity: 1,
        date: DateTime.now().subtract(const Duration(hours: 10)),
        note: 'Commande client',
      ),
    ],
    3: [
      UiMovement(
        id: 4,
        productId: 3,
        type: UiMovementType.input,
        quantity: 20,
        date: DateTime.now().subtract(const Duration(days: 7)),
        note: 'Stock initial',
      ),
    ],
  };

  List<String> get _categories {
    final set = <String>{'Toutes'};
    for (final p in _products) {
      set.add(p.category);
    }
    return set.toList();
  }

  List<UiProduct> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _products.where((p) {
      final matchesText = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.reference.toLowerCase().contains(q);
      final matchesCat = _selectedCategory == 'Toutes' || p.category == _selectedCategory;
      return matchesText && matchesCat;
    }).toList();
  }

  Future<void> _openAdd() async {
    final created = await Navigator.of(context).push<UiProduct>(
      MaterialPageRoute(builder: (_) => const ProductFormPage()),
    );
    if (created != null) {
      setState(() => _products.add(created));
    }
  }

  Future<void> _openEdit(UiProduct p) async {
    final updated = await Navigator.of(context).push<UiProduct>(
      MaterialPageRoute(builder: (_) => ProductFormPage(existing: p)),
    );
    if (updated != null) {
      final idx = _products.indexWhere((x) => x.id == p.id);
      if (idx >= 0) setState(() => _products[idx] = updated);
    }
  }

  void _openDetail(UiProduct p) {
    final movements = _movementsByProductId[p.id] ?? const <UiMovement>[];
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(product: p, movements: movements),
      ),
    );
  }

  Future<void> _deleteProduct(UiProduct p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer'),
        content: Text('Supprimer "${p.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (ok == true) {
      setState(() {
        _products.removeWhere((x) => x.id == p.id);
        _movementsByProductId.remove(p.id);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produit supprimé')),
        );
      }
    }
  }

  void _openLowStock() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LowStockPage(
          products: _products,
          onOpenProduct: (p) {
            Navigator.pop(context); 
            _openDetail(p); 
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Produits'),
        actions: [
          IconButton(
            onPressed: _openLowStock,
            icon: const Icon(Icons.warning_amber_rounded),
            tooltip: 'Alertes stock faible',
          ),
          IconButton(
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir',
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
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Rechercher (nom ou référence)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _selectedCategory,
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCategory = v ?? 'Toutes'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: list.isEmpty
                  ? const EmptyState(
                      title: 'Aucun produit',
                      subtitle: 'Ajoute un produit avec le bouton +',
                    )
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final p = list[i];
                        return ProductTile(
                          product: p,
                          onTap: () => _openDetail(p),
                          onEdit: () => _openEdit(p),
                          onDelete: () => _deleteProduct(p),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
