import '../constants.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';


class DBService {
  static final DBService _instance = DBService._internal();
  static Database? _database; 

  factory DBService() {
    return _instance;
  }

  DBService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  
 Future<Database> initDatabase() async {
  final dbDir = await getDatabasesPath();
  final path = join(dbDir, 'inventory.db');
  print('DB DIR = $dbDir');
  print('DB PATH = $path');

  return await openDatabase(
    path,
    version: 1,
    onCreate: _onCreate,
  );
}


  Future<void> _onCreate(Database db, int version) async {
    
    await db.execute('''
      CREATE TABLE ${Constants.tableProducts} (
        ${Constants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${Constants.colName} TEXT,
        ${Constants.colReference} TEXT UNIQUE,
        ${Constants.colCategory} TEXT,
        ${Constants.colQuantity} INTEGER,
        ${Constants.colMinQuantity} INTEGER,
        ${Constants.colPrice} REAL,
        ${Constants.colImagePath} TEXT,
        ${Constants.colQrData} TEXT
      );
    ''');

    
    await db.execute('''
      CREATE TABLE ${Constants.tableStockMovements} (
        ${Constants.colMovementId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${Constants.colProductId} INTEGER,
        ${Constants.colType} TEXT,
        ${Constants.colMovementQuantity} INTEGER,
        ${Constants.colDate} TEXT,
        ${Constants.colNote} TEXT,
        FOREIGN KEY (${Constants.colProductId}) REFERENCES ${Constants.tableProducts}(${Constants.colId})
      );
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_reference ON ${Constants.tableProducts}(${Constants.colReference});
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_category ON ${Constants.tableProducts}(${Constants.colCategory});
    ''');
  }


  Future<void> insertProduct(Product product) async {
    final db = await database;

    int id = await db.insert(
      Constants.tableProducts, 
      product.toMap(), 
      conflictAlgorithm: ConflictAlgorithm.replace
    );

    product.id = id; 
    print('Product inserted with ID: $id');
  }


  Future<List<Product>> getAllProducts({bool sortByName = true}) async {
    final db = await database;
    String orderBy = sortByName ? '${Constants.colName} ASC' : '${Constants.colId} DESC';
    var res = await db.query(Constants.tableProducts, orderBy: orderBy);
    return res.isNotEmpty ? res.map((e) => Product.fromMap(e)).toList() : [];
  }

  Future<Product?> getProductById(int id) async {
    final db = await database;
    var res = await db.query(
      Constants.tableProducts,
      where: '${Constants.colId} = ?',
      whereArgs: [id],
    );
    return res.isNotEmpty ? Product.fromMap(res.first) : null;
  }

  Future<Product?> getProductByReference(String reference) async {
    final db = await database;
    var res = await db.query(
      Constants.tableProducts,
      where: '${Constants.colReference} = ?',
      whereArgs: [reference],
    );
    return res.isNotEmpty ? Product.fromMap(res.first) : null;
  }

  Future<Product?> getProductByQrData(String qrData) async {
    final db = await database;
    var res = await db.query(
      Constants.tableProducts,
      where: '${Constants.colQrData} = ?',
      whereArgs: [qrData],
    );
    return res.isNotEmpty ? Product.fromMap(res.first) : null;
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      Constants.tableProducts,
      product.toMap(),
      where: '${Constants.colId} = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;

    await db.delete(
      Constants.tableStockMovements,
      where: '${Constants.colProductId} = ?',
      whereArgs: [id],
    );

    
    return await db.delete(
      Constants.tableProducts,
      where: '${Constants.colId} = ?',
      whereArgs: [id],
    );
  }

  
  
  Future<int> insertMovement(StockMovement movement) async {
    final db = await database;
    return await db.insert(Constants.tableStockMovements, movement.toMap());
  }

  
  Future<void> applyMovement(int productId, MovementType type, int qty, String note) async {
    final db = await database;

    await db.transaction((txn) async {
      
      var productResult = await txn.query(
        Constants.tableProducts,
        where: '${Constants.colId} = ?',
        whereArgs: [productId],
      );

      if (productResult.isEmpty) {
        throw Exception('Product not found');
      }

      var product = Product.fromMap(productResult.first);

      
      if (type == MovementType.outType && qty > product.quantity) {
        throw Exception('Not enough stock');
      }

      
      int newQuantity = type == MovementType.inType ? product.quantity + qty : product.quantity - qty;

      await txn.update(
        Constants.tableProducts,
        {Constants.colQuantity: newQuantity},
        where: '${Constants.colId} = ?',
        whereArgs: [productId],
      );

      if (newQuantity < product.minQuantity) {
        print('ALERT: Product ${product.name} is low in stock!');
      }

      StockMovement movement = StockMovement(
        id: 0,
        productId: productId,
        type: type,
        quantity: qty,
        date: DateTime.now().toIso8601String(),
        note: note,
      );

      await txn.insert(
        Constants.tableStockMovements, 
        movement.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace
      );
    });
  }

  
  Future<List<StockMovement>> getMovementsByProduct(int productId) async {
    final db = await database;
    var res = await db.query(
      Constants.tableStockMovements,
      where: '${Constants.colProductId} = ?',
      whereArgs: [productId],
      orderBy: '${Constants.colDate} DESC',
    );

    return res.isNotEmpty
        ? res.map((e) => StockMovement.fromMap(e)).toList()
        : [];
  }

  
  Future<List<StockMovement>> getAllMovements() async {
    final db = await database;
    var res = await db.query(
      Constants.tableStockMovements,
      orderBy: '${Constants.colDate} DESC',
    );

    return res.isNotEmpty
        ? res.map((e) => StockMovement.fromMap(e)).toList()
        : [];
  }

  Future<List<Product>> searchProducts(String query) async {
    final db = await database;

    if (query.isEmpty) {
      return await getAllProducts();
    }

    var res = await db.query(
      Constants.tableProducts,
      where: '${Constants.colName} LIKE ? OR ${Constants.colReference} LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );

    return res.isNotEmpty ? res.map((e) => Product.fromMap(e)).toList() : [];
  }

  Future<List<Product>> filterByCategory(String category) async {
    final db = await database;

    var res = await db.query(
      Constants.tableProducts,
      where: '${Constants.colCategory} = ?',
      whereArgs: [category],
    );

    return res.isNotEmpty ? res.map((e) => Product.fromMap(e)).toList() : [];
  }


  Future<List<Product>> searchAndFilter(String query, {String? category}) async {
    final db = await database;

    String whereClause = '';
    List<String> whereArgs = [];

    if (query.isNotEmpty) {
      whereClause += '(${Constants.colName} LIKE ? OR ${Constants.colReference} LIKE ?)';
      whereArgs.add('%$query%');
      whereArgs.add('%$query%');
    }

    if (category != null && category.isNotEmpty) {
      if (whereClause.isNotEmpty) {
        whereClause += ' AND ';
      }
      whereClause += '${Constants.colCategory} = ?';
      whereArgs.add(category);
    }

    var res = await db.query(
      Constants.tableProducts,
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
    );

    return res.isNotEmpty ? res.map((e) => Product.fromMap(e)).toList() : [];
  }

  Future<List<Map<String, dynamic>>> getLatestMovements(int limit) async {
    final db = await database;

    var res = await db.rawQuery('''
      SELECT
        sm.${Constants.colMovementId},
        sm.${Constants.colProductId},
        sm.${Constants.colType},
        sm.${Constants.colMovementQuantity},
        sm.${Constants.colDate},
        sm.${Constants.colNote},
        p.${Constants.colName},
        p.${Constants.colReference}
      FROM ${Constants.tableStockMovements} sm
      INNER JOIN ${Constants.tableProducts} p
      ON sm.${Constants.colProductId} = p.${Constants.colId}
      ORDER BY sm.${Constants.colDate} DESC
      LIMIT ?
    ''', [limit]);

    return res;
  }

  
  Future<List<Product>> getLowStockProducts() async {
    final db = await database;

    var res = await db.query(
      Constants.tableProducts,
      where: '${Constants.colQuantity} < ${Constants.colMinQuantity}',
    );

    return res.isNotEmpty ? res.map((e) => Product.fromMap(e)).toList() : [];
  }


  Future<int> getLowStockCount() async {
    final db = await database;

    var res = await db.rawQuery('''
    SELECT COUNT(*) FROM ${Constants.tableProducts}
    WHERE ${Constants.colQuantity} < ${Constants.colMinQuantity}
  ''');

    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<int> getTotalProducts() async {
    final db = await database;

    var res = await db.rawQuery('SELECT COUNT(*) FROM ${Constants.tableProducts}');

    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<double> getTotalStockValue() async {
    final db = await database;

    var res = await db.rawQuery('''
    SELECT SUM(${Constants.colQuantity} * ${Constants.colPrice}) AS total_stock_value
    FROM ${Constants.tableProducts}
  ''');

    if (res.isEmpty || res.first['total_stock_value'] == null) {
      return 0.0;
    }

    var value = res.first['total_stock_value'];
    return value is int ? value.toDouble() : value as double;
  }
}