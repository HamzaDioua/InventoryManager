import 'package:flutter/material.dart';
import '../../widgets/empty_state.dart';
import 'ui_movement.dart';

class MovementHistoryPage extends StatefulWidget {
  final String productName;
  final List<UiMovement> movements;

  const MovementHistoryPage({
    super.key,
    required this.productName,
    required this.movements,
  });

  @override
  State<MovementHistoryPage> createState() => _MovementHistoryPageState();
}

class _MovementHistoryPageState extends State<MovementHistoryPage> {
  String _filter = 'Tous'; // Tous | Entrées | Sorties

  List<UiMovement> get _filtered {
    final sorted = [...widget.movements]..sort((a, b) => b.date.compareTo(a.date));

    if (_filter == 'Entrées') {
      return sorted.where((m) => m.type == UiMovementType.input).toList();
    }
    if (_filter == 'Sorties') {
      return sorted.where((m) => m.type == UiMovementType.output).toList();
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: Text('Mouvements • ${widget.productName}'),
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
                  selected: _filter == 'Tous',
                  onSelected: (_) => setState(() => _filter = 'Tous'),
                ),
                ChoiceChip(
                  label: const Text('Entrées'),
                  selected: _filter == 'Entrées',
                  onSelected: (_) => setState(() => _filter = 'Entrées'),
                ),
                ChoiceChip(
                  label: const Text('Sorties'),
                  selected: _filter == 'Sorties',
                  onSelected: (_) => setState(() => _filter = 'Sorties'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: list.isEmpty
                  ? const EmptyState(
                      title: 'Aucun mouvement',
                      subtitle: 'Aucun historique disponible pour ce produit.',
                    )
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final m = list[i];
                        final isIn = m.type == UiMovementType.input;
                        return Card(
                          child: ListTile(
                            leading: Icon(isIn ? Icons.call_received : Icons.call_made),
                            title: Text('${m.typeLabel} • ${m.quantity}'),
                            subtitle: Text(
                              '${m.date.toLocal()}'.split('.').first + (m.note?.isNotEmpty == true ? '\nNote: ${m.note}' : ''),
                            ),
                          ),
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
