class CartItem {
  final String partId;
  final String name;
  final String partNumber;
  final String imageUrl;
  final double unitPrice;
  int quantity;

  CartItem({
    required this.partId,
    required this.name,
    required this.partNumber,
    required this.imageUrl,
    required this.unitPrice,
    this.quantity = 1,
  });

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toMap() => {
        'partId': partId,
        'name': name,
        'partNumber': partNumber,
        'imageUrl': imageUrl,
        'unitPrice': unitPrice,
        'quantity': quantity,
      };

  factory CartItem.fromMap(Map<String, dynamic> map) => CartItem(
        partId: map['partId'] ?? '',
        name: map['name'] ?? '',
        partNumber: map['partNumber'] ?? '',
        imageUrl: map['imageUrl'] ?? '',
        unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0,
        quantity: map['quantity'] as int? ?? 1,
      );

  CartItem copyWith({int? quantity}) => CartItem(
        partId: partId,
        name: name,
        partNumber: partNumber,
        imageUrl: imageUrl,
        unitPrice: unitPrice,
        quantity: quantity ?? this.quantity,
      );
}
