class Constants {
  // Nom des tables
  static const String tableProducts = 'products';
  static const String tableStockMovements = 'stock_movements';

  // Colonnes de la table Products
  static const String colId = 'id';
  static const String colName = 'name';
  static const String colReference = 'reference';
  static const String colCategory = 'category';
  static const String colQuantity = 'quantity';
  static const String colMinQuantity = 'minQuantity';
  static const String colPrice = 'price';
  static const String colImagePath = 'imagePath';
  static const String colQrData = 'qrData';

  // Colonnes de la table Stock Movements
  static const String colMovementId = 'id';
  static const String colProductId = 'productId';
  static const String colType = 'type';
  static const String colMovementQuantity = 'quantity';
  static const String colDate = 'date';
  static const String colNote = 'note';
}
