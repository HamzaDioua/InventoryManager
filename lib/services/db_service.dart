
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

 
  Future<int> insertMovement(StockMovement movement) async {
    final db = await database;
    return await db.insert(Constants.tableStockMovements, movement.toMap());
  }

  // Autres méthodes pour gérer les produits et mouvements peuvent être ajoutées ici...
}
