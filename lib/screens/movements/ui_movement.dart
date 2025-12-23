enum UiMovementType { input, output }

class UiMovement {
  final int id;
  final int productId;
  final UiMovementType type;
  final int quantity;
  final DateTime date;
  final String? note;

  const UiMovement({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.date,
    this.note,
  });

  String get typeLabel => type == UiMovementType.input ? 'Entrée' : 'Sortie';
}
