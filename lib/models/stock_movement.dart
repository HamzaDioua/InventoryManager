import '../constants.dart';

enum MovementType { inType, outType }

class StockMovement {
  int id;
  int productId;
  MovementType type;
  int quantity;
  String date;
  String note;

  StockMovement({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.date,
    required this.note,
  });

  Map<String, dynamic> toMap() {
    final map = {
      Constants.colProductId: productId,
      Constants.colType: type.toString().split('.').last,
      Constants.colMovementQuantity: quantity,
      Constants.colDate: date,
      Constants.colNote: note,
    };
    
    // N'inclure l'ID que s'il n'est pas 0 (pour les updates)
    if (id != 0) {
      map[Constants.colMovementId] = id;
    }
    
    return map;
  }

  factory StockMovement.fromMap(Map<String, dynamic> map) {
    return StockMovement(
      id: map[Constants.colMovementId],
      productId: map[Constants.colProductId],
      type: MovementType.values.firstWhere(
        (e) => e.toString().split('.').last == map[Constants.colType],
      ),
      quantity: map[Constants.colMovementQuantity],
      date: map[Constants.colDate],
      note: map[Constants.colNote],
    );
  }

  static bool validateQuantity(int quantity) => quantity >= 0;
}