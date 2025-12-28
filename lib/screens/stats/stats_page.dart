import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../models/stock_movement.dart';
import '../../providers/inventory_provider.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;

    final provider = context.read<InventoryProvider>();
    provider.refreshAllMovements();
    provider.refreshProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        final movements = provider.allMovements;
        final counts = provider.movementCountsFromAllMovements(movements);
        final entries = counts['entries'] ?? 0;
        final exits = counts['exits'] ?? 0;

        final byCategory = provider.stockValueByCategory;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Statistiques'),
            backgroundColor: Colors.teal,
            actions: [
              IconButton(
                onPressed: () async {
                  await provider.refreshAllMovements();
                  await provider.refreshProducts();
                },
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildEntriesVsExitsChart(entries, exits),
                const SizedBox(height: 32),
                _buildValueByCategoryChart(byCategory),
                const SizedBox(height: 32),
                _buildAllMovements(provider),
              ],
            ),
          ),
        );
      },
    );
  }

  // -----------------------------
  // Helpers (MAD formatting)
  // -----------------------------
  String _formatMadAxis(double v) {
    // axe Y: court et lisible
    if (v >= 1000000) {
      return '${(v / 1000000).toStringAsFixed(1)}M';
    }
    if (v >= 1000) {
      return '${(v / 1000).toStringAsFixed(0)}k';
    }
    return v.toStringAsFixed(0);
  }

  String _formatMadFull(double v) {
    // affichage dans UI si besoin (ex: 17 500 MAD)
    final s = v.toStringAsFixed(0);
    final withSpace = s.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]} ',
    );
    return '$withSpace MAD';
  }

  double _niceInterval(double maxY) {
    // interval "propre" pour l'axe Y
    if (maxY <= 0) return 1;
    final candidates = <double>[500, 1000, 2000, 5000, 10000, 20000, 50000, 100000];
    for (final c in candidates) {
      if (maxY / c <= 6) return c; // ~ <= 6 lignes
    }
    return (maxY / 5).ceilToDouble();
  }

  // -----------------------------
  // Pie chart: entries vs exits
  // -----------------------------
  Widget _buildEntriesVsExitsChart(int entries, int exits) {
    final total = entries + exits;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Entrées vs Sorties',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (total == 0)
              SizedBox(
                height: 200,
                child: Center(
                  child: Text(
                    'Aucun mouvement pour le moment',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
              )
            else
              SizedBox(
                height: 220,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 35,
                    sections: [
                      PieChartSectionData(
                        value: entries.toDouble(),
                        title: 'Entrées\n$entries',
                        color: Colors.green,
                        radius: 80,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      PieChartSectionData(
                        value: exits.toDouble(),
                        title: 'Sorties\n$exits',
                        color: Colors.orange,
                        radius: 80,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // -----------------------------
  // Bar chart: value by category
  // -----------------------------
  Widget _buildValueByCategoryChart(Map<String, double> byCategory) {
    if (byCategory.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Aucune donnée catégorie',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      );
    }

    final keys = byCategory.keys.toList()..sort();
    final values = keys.map((k) => byCategory[k] ?? 0).toList();

    final maxVal = values.isEmpty ? 0.0 : values.reduce((a, b) => a > b ? a : b);
    final interval = _niceInterval(maxVal);
    final maxY = (maxVal <= 0) ? 1.0 : (maxVal + interval); // un peu de marge en haut

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Valeur du stock par catégorie',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Montants en MAD',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 260,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: maxY,
                  barGroups: List.generate(keys.length, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: values[i],
                          width: 18,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ],
                    );
                  }),
                  titlesData: FlTitlesData(
                    // ✅ AXE Y FIXÉ: labels lisibles + espace réservé
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 64,
                        interval: interval,
                    getTitlesWidget: (value, meta) {
                            final label = _formatMadAxis(value);
                            return SideTitleWidget(
                              meta: meta,
                              space: 8,
                              child: SizedBox(
                                width: 58,
                                child: Text(
                                  label,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            );
                          },
                      ),
                    ),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= keys.length) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: SizedBox(
                              width: 70,
                              child: Text(
                                keys[i],
                                style: const TextStyle(fontSize: 10),
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: const FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                  // optionnel: afficher tooltip avec MAD complet
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final cat = keys[group.x.toInt()];
                        final val = values[group.x.toInt()];
                        return BarTooltipItem(
                          '$cat\n${_formatMadFull(val)}',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -----------------------------
  // List all movements
  // -----------------------------
  Widget _buildAllMovements(InventoryProvider provider) {
    final list = provider.allMovements;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tous les mouvements',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (provider.loadingMovements && list.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (list.isEmpty)
              Text('Aucun mouvement', style: TextStyle(color: Colors.grey.shade600))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final m = list[index];
                  final p = provider.products.where((x) => x.id == m.productId).toList();
                  final productName = p.isNotEmpty ? p.first.name : 'Produit #${m.productId}';

                  final date = _parseDate(m.date);
                  final isEntry = m.type == MovementType.inType;

                  return ListTile(
                    leading: CircleAvatar(
                      child: Icon(isEntry ? Icons.add : Icons.remove),
                    ),
                    title: Text(productName),
                    subtitle: Text('${isEntry ? 'Entrée' : 'Sortie'} - ${m.quantity} | ${m.note}'),
                    trailing: Text(_formatDate(date), style: const TextStyle(fontSize: 12)),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  DateTime _parseDate(String iso) {
    try {
      return DateTime.parse(iso);
    } catch (_) {
      return DateTime.now();
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month $hour:$minute';
  }
}
