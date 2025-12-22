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
    return {
      Constants.colMovementId: id,
      Constants.colProductId: productId,
      Constants.colType: type.toString().split('.').last,
      Constants.colMovementQuantity: quantity,
      Constants.colDate: date,
      Constants.colNote: note,
    };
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