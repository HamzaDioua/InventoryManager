import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/stock_movement.dart';
import '../../providers/inventory_provider.dart';
import '../../widgets/empty_state.dart';

class MovementHistoryPage extends StatefulWidget {
  final int productId;

  const MovementHistoryPage({
    super.key,
    required this.productId,
  });

  @override
  State<MovementHistoryPage> createState() => _MovementHistoryPageState();
}

class _MovementHistoryPageState extends State<MovementHistoryPage> {
  String _filter = 'all'; // all | in | out

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<InventoryProvider>().refreshMovementsForProduct(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        final name = provider.productNameById(widget.productId);

        final raw = provider.movementsForProduct.where((m) => m.productId == widget.productId).toList();

        final list = raw.where((m) {
          if (_filter == 'in') return m.type == MovementType.inType;
          if (_filter == 'out') return m.type == MovementType.outType;
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text('Mouvements • $name'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => provider.refreshMovementsForProduct(widget.productId),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Tous'),
                      selected: _filter == 'all',
                      onSelected: (_) => setState(() => _filter = 'all'),
                    ),
                    ChoiceChip(
                      label: const Text('Entrées'),
                      selected: _filter == 'in',
                      onSelected: (_) => setState(() => _filter = 'in'),
                    ),
                    ChoiceChip(
                      label: const Text('Sorties'),
                      selected: _filter == 'out',
                      onSelected: (_) => setState(() => _filter = 'out'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: provider.loadingMovements && raw.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : list.isEmpty
                          ? const EmptyState(
                              title: 'Aucun mouvement',
                              subtitle: 'Scanne un produit pour enregistrer une entrée/sortie.',
                            )
                          : ListView.builder(
                              itemCount: list.length,
                              itemBuilder: (_, i) {
                                final m = list[i];
                                final isEntry = m.type == MovementType.inType;
                                return Card(
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: isEntry ? Colors.green : Colors.orange,
                                      child: Icon(isEntry ? Icons.add : Icons.remove, color: Colors.white),
                                    ),
                                    title: Text('${isEntry ? 'Entrée' : 'Sortie'} • ${m.quantity}'),
                                    subtitle: Text(
                                      '${_formatDate(m.date)}${m.note.trim().isNotEmpty ? '\nNote: ${m.note}' : ''}',
                                    ),
                                    isThreeLine: m.note.trim().isNotEmpty,
                                  ),
                                );
                              },
                            ),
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
