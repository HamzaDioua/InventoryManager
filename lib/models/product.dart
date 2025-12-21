class Product {
 int id;
  String name;
  String reference;
  String category;
  int quantity;
  int minQuantity;
  double price;
  String imagePath;
  String qrData;

  Product({required this.id,
    required this.name,
    required this.reference,
    required this.category,
    required this.quantity,
    required this.minQuantity,
    required this.price,
    required this.imagePath,
    required this.qrData});
  Map<String,dynamic>toMap(){
    return {
      'id': id,
      'name': name,
      'reference': reference,
      'category': category,
      'quantity': quantity,
      'minQuantity': minQuantity,
      'price': price,
      'imagePath': imagePath,
      'qrData': qrData,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
  return Product(
    id: map['id'] ?? 0,  
    name: map['name'] ?? '',  
    reference: map['reference'] ?? '',  
    category: map['category'] ?? '',  
    quantity: map['quantity'] ?? 0,  
    minQuantity: map['minQuantity'] ?? 0, 
    price: map['price'] ?? 0.0,  
    imagePath: map['imagePath'] ?? '',  
    qrData: map['qrData'] ?? '',  
  );
}

  static bool validateQuantity(int quantity) => quantity >= 0;
  static bool validateMinQuantity(int minQuantity) => minQuantity >= 0;
  static bool validatePrice(double price) => price >= 0;
  static bool validateReference(String reference) => reference.isNotEmpty;
   
}