class UiProduct {
  final int id;
  final String name;
  final String reference;
  final String category;
  final int quantity;
  final int minQuantity;
  final double price;

  const UiProduct({
    required this.id,
    required this.name,
    required this.reference,
    required this.category,
    required this.quantity,
    required this.minQuantity,
    required this.price,
  });

  UiProduct copyWith({
    String? name,
    String? reference,
    String? category,
    int? quantity,
    int? minQuantity,
    double? price,
  }) {
    return UiProduct(
      id: id,
      name: name ?? this.name,
      reference: reference ?? this.reference,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      minQuantity: minQuantity ?? this.minQuantity,
      price: price ?? this.price,
    );
  }
}
