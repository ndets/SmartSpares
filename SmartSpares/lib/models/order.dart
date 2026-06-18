enum OrderStatus { pending, confirmed, shipped, delivered, cancelled }

class OrderItem {
  final String partId;
  final String name;
  final String partNumber;
  final double unitPrice;
  final int quantity;

  const OrderItem({
    required this.partId,
    required this.name,
    required this.partNumber,
    required this.unitPrice,
    required this.quantity,
  });

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toMap() => {
        'partId': partId,
        'name': name,
        'partNumber': partNumber,
        'unitPrice': unitPrice,
        'quantity': quantity,
      };

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        partId: map['partId'] ?? '',
        name: map['name'] ?? '',
        partNumber: map['partNumber'] ?? '',
        unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0,
        quantity: map['quantity'] as int? ?? 1,
      );
}

class Order {
  final String id;
  final DateTime createdAt;
  final List<OrderItem> items;
  final double total;
  final OrderStatus status;
  final bool isMechanicOrder;

  const Order({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.total,
    required this.status,
    required this.isMechanicOrder,
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  Map<String, dynamic> toMap() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'items': items.map((i) => i.toMap()).toList(),
        'total': total,
        'status': status.name,
        'isMechanicOrder': isMechanicOrder,
      };

  factory Order.fromMap(Map<String, dynamic> map) => Order(
        id: map['id'] ?? '',
        createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
        items: (map['items'] as List<dynamic>? ?? [])
            .map((item) => OrderItem.fromMap(Map<String, dynamic>.from(item as Map)))
            .toList(),
        total: (map['total'] as num?)?.toDouble() ?? 0,
        status: OrderStatus.values.firstWhere(
          (s) => s.name == map['status'],
          orElse: () => OrderStatus.pending,
        ),
        isMechanicOrder: map['isMechanicOrder'] as bool? ?? false,
      );
}
