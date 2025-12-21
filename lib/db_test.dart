import 'services/db_service.dart';
import 'models/product.dart';
import 'package:flutter/widgets.dart';

Future<void> testDatabase() async {
  final dbService = DBService();

 
  Product newProduct = Product(
    id: 0, 
    name: 'Product 1',
    reference: 'P001',
    category: 'Category 1',
    quantity: 10,
    minQuantity: 5,
    price: 100.0,
    imagePath: '',
    qrData: 'QR001',
  );


  int id = await dbService.insertProduct(newProduct);
  print('Product inserted with ID: $id');


  Product? product = await dbService.getProductById(id);
  print('Product by ID: ${product?.name}');

  
  product = await dbService.getProductByReference('P001');
  print('Product by Reference: ${product?.name}');

  
  newProduct.name = 'Updated Product';
  await dbService.updateProduct(newProduct);
  product = await dbService.getProductById(id);
  print('Updated Product: ${product?.name}');

  await dbService.deleteProduct(id);
  product = await dbService.getProductById(id);
  print('Deleted Product: ${product == null ? 'Deleted' : 'Exists'}');
}

void main() async {
  
  WidgetsFlutterBinding.ensureInitialized();

  
  await testDatabase();
}
