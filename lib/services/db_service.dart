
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
    String path = join(await getDatabasesPath(), 'inventory.db');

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


  Future<int> insertProduct(Product product) async {
    final db = await database;
    return await db.insert(Constants.tableProducts, product.toMap());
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

  
}
