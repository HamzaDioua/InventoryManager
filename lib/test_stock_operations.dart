import 'services/db_service.dart';
import 'models/product.dart';
import 'models/stock_movement.dart';
import 'package:flutter/widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await testStockOperations();
}

Future<void> testStockOperations() async {
  final dbService = DBService();

  // Nettoyage de la base de données avant les tests
  print('=== Cleaning database before tests ===');
  await cleanDatabase(dbService);

  print('\n=== Starting tests ===\n');

  // 1. Ajouter des produits pour les tests
  Product product1 = Product(
    name: 'Product A',
    reference: 'P001',
    category: 'Category 1',
    quantity: 10,
    minQuantity: 5,
    price: 100.0,
    imagePath: '',
    qrData: 'QR001',
  );
  await dbService.insertProduct(product1);

  // Vérifier que l'ID a bien été attribué après l'insertion
  print('Product 1 ID: ${product1.id}');

  Product product2 = Product(
    name: 'Product B',
    reference: 'P002',
    category: 'Category 2',
    quantity: 3,
    minQuantity: 5,
    price: 150.0,
    imagePath: '',
    qrData: 'QR002',
  );
  await dbService.insertProduct(product2);

  Product product3 = Product(
    name: 'Product C',
    reference: 'P003',
    category: 'Category 1',
    quantity: 20,
    minQuantity: 10,
    price: 200.0,
    imagePath: '',
    qrData: 'QR003',
  );
  await dbService.insertProduct(product3);

  print("Added 3 products to the database\n");

  // 2. Test de "Sortie > stock" ⇒ erreur (refus)
  try {
    print("Testing exit movement with greater quantity than stock...");
    await dbService.applyMovement(
      product1.id!, 
      MovementType.outType, 
      15, 
      'Attempt to remove more stock than available'
    );
    print('ERROR: Should have thrown exception!');
  } catch (e) {
    print('✓ Expected error caught: $e\n');
  }

  // 3. Test de "Entrée" ⇒ stock augmente + mouvement enregistré
  print("Testing stock entry...");
  await dbService.applyMovement(product1.id!, MovementType.inType, 5, 'Stock entry');
  var updatedProduct1 = await dbService.getProductById(product1.id!);
  print('✓ Product A after stock entry: ${updatedProduct1?.quantity} (expected: 15)\n');

  // 4. Test de "Sortie" ⇒ stock diminue + mouvement enregistré
  print("Testing stock exit...");
  await dbService.applyMovement(product2.id!, MovementType.outType, 3, 'Stock exit');
  var updatedProduct2 = await dbService.getProductById(product2.id!);
  print('✓ Product B after stock exit: ${updatedProduct2?.quantity} (expected: 0)\n');

  // 5. Vérifier la valeur totale du stock après mouvements
  double totalStockValue = await dbService.getTotalStockValue();
  print('Total stock value after movements: ${totalStockValue.toStringAsFixed(2)}');
  print('  Expected: ${(15 * 100.0 + 0 * 150.0 + 20 * 200.0).toStringAsFixed(2)}\n');

  // 6. Vérifier le comptage des produits en alerte (quantity < minQuantity)
  int lowStockCount = await dbService.getLowStockCount();
  print('Low stock count: $lowStockCount (expected: 1 - Product B)\n');

  // 7. Vérifier les produits en alerte de stock faible
  var lowStockProducts = await dbService.getLowStockProducts();
  print('Low stock products:');
  if (lowStockProducts.isEmpty) {
    print('  None');
  } else {
    for (var product in lowStockProducts) {
      print('  - ${product.name}: Quantity=${product.quantity}, MinQuantity=${product.minQuantity}');
    }
  }
  print('');

  // 8. Test de `getTotalProducts()` - Devrait retourner 3
  int totalProducts = await dbService.getTotalProducts();
  print('Total products in database: $totalProducts (expected: 3)\n');

  // 9. Nettoyer avant le jeu de données de test
  print('=== Preparing test dataset ===');
  await cleanDatabase(dbService);
  await prepareTestData(dbService);

  // 10. Vérifier le total des produits et la valeur du stock après le jeu de données
  int totalProductsAfterTest = await dbService.getTotalProducts();
  double totalStockValueAfterTest = await dbService.getTotalStockValue();
  
  print('\n=== Final Results ===');
  print('Total products after test: $totalProductsAfterTest (expected: 10)');
  print('Total stock value after test: ${totalStockValueAfterTest.toStringAsFixed(2)}');
  
  // Calcul attendu : 
  // Produits 1-5: (20+5)*prix, Produits 6-10: (20-3)*prix
  double expectedValue = 0;
  for (int i = 1; i <= 5; i++) {
    expectedValue += 25 * (100.0 + i * 10.0);
  }
  for (int i = 6; i <= 10; i++) {
    expectedValue += 17 * (100.0 + i * 10.0);
  }
  print('Expected value: ${expectedValue.toStringAsFixed(2)}');
  
  print('\n=== All tests completed ===');
}

Future<void> cleanDatabase(DBService dbService) async {
  final db = await dbService.database;
  
  // Supprimer tous les mouvements
  await db.delete('stock_movements');
  
  // Supprimer tous les produits
  await db.delete('products');
  
  // Réinitialiser les compteurs auto-increment
  await db.execute('DELETE FROM sqlite_sequence WHERE name="products"');
  await db.execute('DELETE FROM sqlite_sequence WHERE name="stock_movements"');
  
  print('✓ Database cleaned');
}

Future<void> prepareTestData(DBService dbService) async {
  // Ajouter 10 produits fictifs
  for (int i = 1; i <= 10; i++) {
    Product product = Product(
      name: 'Test Product $i',
      reference: 'TEST00$i',
      category: 'Category ${i % 2 == 0 ? 'A' : 'B'}',
      quantity: 20,
      minQuantity: 5,
      price: 100.0 + i * 10.0,
      imagePath: '',
      qrData: 'QRTEST00$i',
    );
    await dbService.insertProduct(product);
  }
  print('✓ Added 10 test products');

  // Ajouter 10 mouvements (5 entrées et 5 sorties)
  for (int i = 1; i <= 5; i++) {
    await dbService.applyMovement(i, MovementType.inType, 5, 'Restocking Product $i');
    await dbService.applyMovement(i + 5, MovementType.outType, 3, 'Sale of Product ${i + 5}');
  }
  print('✓ Applied 10 stock movements (5 in, 5 out)');
}