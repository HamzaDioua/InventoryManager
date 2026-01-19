import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../models/stock_movement.dart';
import '../services/db_service.dart';
import '../services/export_service.dart';

class DashboardMovementItem {
  final bool isEntry;
  final String productName;
  final String productReference;
  final int quantity;
  final DateTime date;
  final String note;

  const DashboardMovementItem({
    required this.isEntry,
    required this.productName,
    required this.productReference,
    required this.quantity,
    required this.date,
    required this.note,
  });
}

class InventoryProvider extends ChangeNotifier {
  final DBService _db = DBService();

  bool _initialized = false;
  bool _initializing = false;

  String? lastError;

  List<Product> products = [];
  List<Product> lowStockProducts = [];
  List<StockMovement> allMovements = [];
  List<StockMovement> movementsForProduct = [];
  List<DashboardMovementItem> recentMovements = [];

  int totalProducts = 0;
  int alertCount = 0;
  double totalStockValue = 0.0;

  String searchQuery = '';
  String? selectedCategory;

  bool loadingProducts = false;
  bool loadingDashboard = false;
  bool loadingMovements = false;

  Future<void> init() async {
    if (_initialized || _initializing) return;
    _initializing = true;
    lastError = null;
    notifyListeners();

    try {
      await _db.database;
      await seedIfEmpty();
      await refreshAll();
      _initialized = true;
    } catch (e) {
      lastError = e.toString();
    } finally {
      _initializing = false;
      notifyListeners();
    }
  }

  Future<void> refreshAll() async {
    await Future.wait([
      refreshProducts(),
      refreshDashboard(),
    ]);
  }

  Future<void> refreshProducts() async {
    loadingProducts = true;
    lastError = null;
    notifyListeners();

    try {
      products = await _db.getAllProducts(sortByName: true);
    } catch (e) {
      lastError = e.toString();
    } finally {
      loadingProducts = false;
      notifyListeners();
    }
  }

  Future<void> addProduct(Product p) async {
    lastError = null;
    notifyListeners();

    try {
      ensureQrData(p);
      await _db.insertProduct(p);
      await refreshAll();
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateProduct(Product p) async {
    lastError = null;
    notifyListeners();

    try {
      ensureQrData(p);
      await _db.updateProduct(p);
      await refreshAll();
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteProduct(int id) async {
    lastError = null;
    notifyListeners();

    try {
      await _db.deleteProduct(id);
      await refreshAll();
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  String productNameById(int productId) {
    try {
      return products.firstWhere((p) => p.id == productId).name;
    } catch (_) {
      return 'Produit #$productId';
    }
  }

  Future<void> search(String query, {String? category}) async {
    loadingProducts = true;
    lastError = null;
    notifyListeners();

    try {
      searchQuery = query;
      selectedCategory = category;
      products = await _db.searchAndFilter(query, category: category);
    } catch (e) {
      lastError = e.toString();
    } finally {
      loadingProducts = false;
      notifyListeners();
    }
  }

  Future<void> seedIfEmpty() async {
    final existing = await _db.getAllProducts();
    if (existing.isNotEmpty) return;

    await _db.insertProduct(Product(
      name: 'Smartphone Android',
      reference: 'REF-001',
      category: 'Électronique',
      quantity: 5,
      minQuantity: 3,
      price: 3500,
      imagePath: '',
      qrData: 'REF-001',
    ));

    await _db.insertProduct(Product(
      name: 'Laptop Pro',
      reference: 'REF-002',
      category: 'Électronique',
      quantity: 2,
      minQuantity: 4,
      price: 8400,
      imagePath: '',
      qrData: 'REF-002',
    ));

    await _db.insertProduct(Product(
      name: 'Clavier',
      reference: 'REF-003',
      category: 'Accessoires',
      quantity: 12,
      minQuantity: 5,
      price: 250,
      imagePath: '',
      qrData: 'REF-003',
    ));
  }

  Future<Product?> findProductByCode(String code) async {
    final c = code.trim();
    if (c.isEmpty) return null;

    try {
      final byQr = await _db.getProductByQrData(c);
      if (byQr != null) return byQr;

      final byRef = await _db.getProductByReference(c);
      return byRef;
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      return null;
    }
  }

  void ensureQrData(Product p) {
    if (p.qrData.trim().isEmpty && p.reference.trim().isNotEmpty) {
      p.qrData = p.reference;
    }
  }

  Future<void> refreshMovementsForProduct(int productId) async {
    loadingMovements = true;
    lastError = null;
    notifyListeners();

    try {
      movementsForProduct = await _db.getMovementsByProduct(productId);
    } catch (e) {
      lastError = e.toString();
    } finally {
      loadingMovements = false;
      notifyListeners();
    }
  }

  Future<void> refreshAllMovements() async {
    loadingMovements = true;
    lastError = null;
    notifyListeners();

    try {
      allMovements = await _db.getAllMovements();
    } catch (e) {
      lastError = e.toString();
    } finally {
      loadingMovements = false;
      notifyListeners();
    }
  }

  Future<void> applyMovement({
    required int productId,
    required MovementType type,
    required int quantity,
    String? note,
  }) async {
    lastError = null;
    notifyListeners();

    try {
      await _db.applyMovement(productId, type, quantity, (note ?? '').trim());
      await refreshAll();
      await refreshMovementsForProduct(productId);
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> refreshDashboard() async {
    loadingDashboard = true;
    lastError = null;
    notifyListeners();

    try {
      totalProducts = await _db.getTotalProducts();
      totalStockValue = await _db.getTotalStockValue();
      alertCount = await _db.getLowStockCount();
      lowStockProducts = await _db.getLowStockProducts();

      final raw = await _db.getLatestMovements(6);
      recentMovements = raw.map(_mapLatestMovement).toList();
    } catch (e) {
      lastError = e.toString();
    } finally {
      loadingDashboard = false;
      notifyListeners();
    }
  }

  DashboardMovementItem _mapLatestMovement(Map<String, dynamic> m) {
    final typeStr = (m['type'] ?? '').toString();
    final isEntry = typeStr == 'inType';

    final dateStr = (m['date'] ?? '').toString();
    DateTime parsed;
    try {
      parsed = DateTime.parse(dateStr);
    } catch (_) {
      parsed = DateTime.now();
    }

    return DashboardMovementItem(
      isEntry: isEntry,
      productName: (m['name'] ?? '').toString(),
      productReference: (m['reference'] ?? '').toString(),
      quantity: (m['quantity'] is int) ? m['quantity'] as int : int.tryParse('${m['quantity']}') ?? 0,
      date: parsed,
      note: (m['note'] ?? '').toString(),
    );
  }

  Map<String, double> get stockValueByCategory {
    final map = <String, double>{};
    for (final p in products) {
      final cat = p.category.isEmpty ? 'Other' : p.category;
      map[cat] = (map[cat] ?? 0) + (p.price * p.quantity);
    }
    return map;
  }

  Map<String, int> movementCountsFromAllMovements(List<StockMovement> movements) {
    int entries = 0;
    int exits = 0;
    for (final m in movements) {
      if (m.type == MovementType.inType) entries++;
      if (m.type == MovementType.outType) exits++;
    }
    return {'entries': entries, 'exits': exits};
  }

  List<String> get categories {
    final set = <String>{};
    for (final p in products) {
      if (p.category.trim().isNotEmpty) set.add(p.category.trim());
    }
    final list = set.toList()..sort();
    return list;
  }

  bool isLowStock(Product p) => p.quantity < p.minQuantity;

  Future<void> exportInventoryToCSV() async {
    lastError = null;
    notifyListeners();

    try {
      await ExportService.exportProductsToCSV(products);
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> exportMovementsToCSV() async {
    lastError = null;
    notifyListeners();

    try {
      final productNamesMap = <int, String>{};
      for (final p in products) {
        if (p.id != null) {
          productNamesMap[p.id!] = p.name;
        }
      }

      await ExportService.exportMovementsToCSV(allMovements, productNamesMap);
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> exportCompleteReport() async {
    lastError = null;
    notifyListeners();

    try {
      await ExportService.exportCompleteReport(
        products,
        totalStockValue,
        alertCount,
      );
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      rethrow;
    }
  }

}
