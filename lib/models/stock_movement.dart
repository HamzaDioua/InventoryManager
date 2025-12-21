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


  Map<String,dynamic>toMap(){
    return{
      'id': id,
      'productId': productId,
      'type': type.toString().split('.').last,
      'quantity': quantity,
      'date': date,
      'note': note,
    };}


  factory StockMovement.fromMap(Map<String,dynamic>map){
    return StockMovement(id:map["id"], 
    productId: map["productId"],
    type: MovementType.values.firstWhere(
          (e) => e.toString().split('.').last == map['type']), 
    quantity: map["quantity"], 
    date: map["date"], 
    note: map["note"]);}


    static bool validateQuantity(int quantity) => quantity >= 0;
}