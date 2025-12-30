import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';

class ExportService {
  
  static Future<void> exportProductsToCSV(List<Product> products) async {
    try {
      
      List<List<dynamic>> rows = [];
      rows.add([
        'ID',
        'Nom',
        'Référence',
        'Catégorie',
        'Quantité',
        'Quantité Min',
        'Prix (DH)',
        'Valeur Stock (DH)',
        'Statut',
        'QR Data',
      ]);

      
      for (var product in products) {
        final stockValue = product.quantity * product.price;
        final status = product.quantity < product.minQuantity ? 'Stock Faible' : 'OK';
        
        rows.add([
          product.id ?? '',
          product.name,
          product.reference,
          product.category,
          product.quantity,
          product.minQuantity,
          product.price.toStringAsFixed(2),
          stockValue.toStringAsFixed(2),
          status,
          product.qrData,
        ]);
      }

      
      String csv = const ListToCsvConverter().convert(rows);

      
      final directory = await _getExportDirectory();
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final filePath = '${directory.path}/inventaire_$timestamp.csv';
      final file = File(filePath);
      await file.writeAsString(csv);

      
      await Share.shareXFiles(
        [XFile(filePath)],
        subject: 'Export Inventaire',
        text: 'Inventaire exporté le ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
      );
    } catch (e) {
      throw Exception('Erreur lors de l\'export CSV: $e');
    }
  }

  static Future<void> exportMovementsToCSV(
    List<StockMovement> movements,
    Map<int, String> productNames,
  ) async {
    try {
      
      List<List<dynamic>> rows = [];
      rows.add([
        'ID',
        'Produit',
        'Type',
        'Quantité',
        'Date',
        'Note',
      ]);

      
      for (var movement in movements) {
        final productName = productNames[movement.productId] ?? 'Produit #${movement.productId}';
        final type = movement.type == MovementType.inType ? 'Entrée' : 'Sortie';
        
        rows.add([
          movement.id,
          productName,
          type,
          movement.quantity,
          movement.date,
          movement.note,
        ]);
      }

      
      String csv = const ListToCsvConverter().convert(rows);

      
      final directory = await _getExportDirectory();
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final filePath = '${directory.path}/mouvements_$timestamp.csv';
      final file = File(filePath);
      await file.writeAsString(csv);

      
      await Share.shareXFiles(
        [XFile(filePath)],
        subject: 'Export Mouvements',
        text: 'Mouvements exportés le ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
      );
    } catch (e) {
      throw Exception('Erreur lors de l\'export CSV: $e');
    }
  }

  
  static Future<void> exportCompleteReport(
    List<Product> products,
    double totalStockValue,
    int lowStockCount,
  ) async {
    try {
      List<List<dynamic>> rows = [];
      
      
      rows.add(['=== STATISTIQUES GÉNÉRALES ===']);
      rows.add(['Total Produits', products.length]);
      rows.add(['Valeur Totale Stock (DH)', totalStockValue.toStringAsFixed(2)]);
      rows.add(['Produits en Stock Faible', lowStockCount]);
      rows.add([]);
      
      
      rows.add(['=== INVENTAIRE COMPLET ===']);
      rows.add([
        'ID',
        'Nom',
        'Référence',
        'Catégorie',
        'Quantité',
        'Quantité Min',
        'Prix (DH)',
        'Valeur Stock (DH)',
        'Statut',
      ]);

      for (var product in products) {
        final stockValue = product.quantity * product.price;
        final status = product.quantity < product.minQuantity ? 'Stock Faible' : 'OK';
        
        rows.add([
          product.id ?? '',
          product.name,
          product.reference,
          product.category,
          product.quantity,
          product.minQuantity,
          product.price.toStringAsFixed(2),
          stockValue.toStringAsFixed(2),
          status,
        ]);
      }

      
      String csv = const ListToCsvConverter().convert(rows);

      
      final directory = await _getExportDirectory();
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final filePath = '${directory.path}/rapport_complet_$timestamp.csv';
      final file = File(filePath);
      await file.writeAsString(csv);

      
      await Share.shareXFiles(
        [XFile(filePath)],
        subject: 'Rapport Complet Inventaire',
        text: 'Rapport complet exporté le ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
      );
    } catch (e) {
      throw Exception('Erreur lors de l\'export du rapport: $e');
    }
  }

  
  static Future<Directory> _getExportDirectory() async {
    if (Platform.isAndroid) {
      
      final directory = await getExternalStorageDirectory();
      final exportDir = Directory('${directory!.path}/Exports');
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }
      return exportDir;
    } else {
      
      return await getApplicationDocumentsDirectory();
    }
  }
}

