import '../constants.dart';

class Product {
  int? id;
  String name;
  String reference;
  String category;
  int quantity;
  int minQuantity;
  double price;
  String imagePath;
  String qrData;

  Product({
    this.id,
    required this.name,
    required this.reference,
    required this.category,
    required this.quantity,
    required this.minQuantity,
    required this.price,
    required this.imagePath,
    required this.qrData,
  });

  Map<String, dynamic> toMap() {
    var map = {
      Constants.colName: name,
      Constants.colReference: reference,
      Constants.colCategory: category,
      Constants.colQuantity: quantity,
      Constants.colMinQuantity: minQuantity,
      Constants.colPrice: price,
      Constants.colImagePath: imagePath,
      Constants.colQrData: qrData,
    };
    
    
    if (id != null) {
      map[Constants.colId] = id!;
    }
    
    return map;
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map[Constants.colId],
      name: map[Constants.colName] ?? '',
      reference: map[Constants.colReference] ?? '',
      category: map[Constants.colCategory] ?? '',
      quantity: map[Constants.colQuantity] ?? 0,
      minQuantity: map[Constants.colMinQuantity] ?? 0,
      price: (map[Constants.colPrice] ?? 0.0).toDouble(),
      imagePath: map[Constants.colImagePath] ?? '',
      qrData: map[Constants.colQrData] ?? '',
    );
  }

  static bool validateQuantity(int quantity) => quantity >= 0;
  static bool validateMinQuantity(int minQuantity) => minQuantity >= 0;
  static bool validatePrice(double price) => price >= 0;
  static bool validateReference(String reference) => reference.isNotEmpty;
}