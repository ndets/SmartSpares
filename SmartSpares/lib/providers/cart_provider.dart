import 'package:flutter/foundation.dart';
import '../data/local_storage_helper.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/spare_part.dart';
import '../models/part.dart';

class CartProvider extends ChangeNotifier {
  final LocalStorageHelper _storage = LocalStorageHelper.instance;

  List<CartItem> _items = [];
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _error;

  List<CartItem> get items => List.unmodifiable(_items);
  List<Order> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => _items.fold(0, (sum, item) => sum + item.lineTotal);
  bool get isEmpty => _items.isEmpty;

  CartProvider() {
    _load();
  }

  Future<void> _load() async {
    _isLoading = true;
    notifyListeners();

    await _storage.initDatabase();
    final cartData = await _storage.getCartItems();
    final orderData = await _storage.getOrders();

    _items = cartData.map(CartItem.fromMap).toList();
    _orders = orderData.map(Order.fromMap).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _persistCart() async {
    await _storage.saveCartItems(_items.map((i) => i.toMap()).toList());
  }

  Future<String?> addSparePart(SparePart part, {required bool isMechanic}) async {
    if (part.availability == Availability.outOfStock) {
      return 'This part is out of stock';
    }

    final unitPrice = isMechanic ? part.mechanicPrice : part.retailPrice;
    return _addItem(
      partId: part.id,
      name: part.name,
      partNumber: part.partNumber,
      imageUrl: part.imageUrl,
      unitPrice: unitPrice,
      maxStock: part.quantity,
    );
  }

  Future<String?> addPart(Part part, {required bool isMechanic}) async {
    if (part.stockCount <= 0) {
      return 'This part is out of stock';
    }

    final unitPrice = isMechanic ? part.priceMechanic : part.priceRetail;
    return _addItem(
      partId: part.id,
      name: part.name,
      partNumber: part.partNumber,
      imageUrl: part.imageUrl,
      unitPrice: unitPrice,
      maxStock: part.stockCount,
    );
  }

  Future<String?> _addItem({
    required String partId,
    required String name,
    required String partNumber,
    required String imageUrl,
    required double unitPrice,
    required int maxStock,
  }) async {
    final existing = _items.indexWhere((i) => i.partId == partId);
    final currentQty = existing >= 0 ? _items[existing].quantity : 0;

    if (currentQty + 1 > maxStock) {
      return 'Only $maxStock available in stock';
    }

    if (existing >= 0) {
      _items[existing].quantity += 1;
    } else {
      _items.add(CartItem(
        partId: partId,
        name: name,
        partNumber: partNumber,
        imageUrl: imageUrl,
        unitPrice: unitPrice,
      ));
    }

    _error = null;
    await _persistCart();
    notifyListeners();
    return null;
  }

  Future<void> updateQuantity(String partId, int quantity) async {
    final index = _items.indexWhere((i) => i.partId == partId);
    if (index == -1) return;

    if (quantity <= 0) {
      await removeItem(partId);
      return;
    }

    final part = await _storage.getPartById(partId);
    final maxStock = part?['stockCount'] as int? ?? quantity;
    _items[index].quantity = quantity.clamp(1, maxStock);

    await _persistCart();
    notifyListeners();
  }

  Future<void> removeItem(String partId) async {
    _items.removeWhere((i) => i.partId == partId);
    await _persistCart();
    notifyListeners();
  }

  Future<void> clearCart() async {
    _items.clear();
    await _storage.clearCart();
    notifyListeners();
  }

  Future<Order?> placeOrder({required bool isMechanicOrder}) async {
    if (_items.isEmpty) {
      _error = 'Your cart is empty';
      notifyListeners();
      return null;
    }

    for (final item in _items) {
      final part = await _storage.getPartById(item.partId);
      final stock = part?['stockCount'] as int? ?? 0;
      if (stock < item.quantity) {
        _error = '${item.name} only has $stock left in stock';
        notifyListeners();
        return null;
      }
    }

    for (final item in _items) {
      final part = await _storage.getPartById(item.partId);
      if (part == null) continue;
      final newStock = (part['stockCount'] as int? ?? 0) - item.quantity;
      await _storage.updatePart(item.partId, {'stockCount': newStock.clamp(0, 99999)});
    }

    final order = Order(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now(),
      items: _items
          .map((item) => OrderItem(
                partId: item.partId,
                name: item.name,
                partNumber: item.partNumber,
                unitPrice: item.unitPrice,
                quantity: item.quantity,
              ))
          .toList(),
      total: subtotal,
      status: OrderStatus.confirmed,
      isMechanicOrder: isMechanicOrder,
    );

    await _storage.saveOrder(order.toMap());
    _orders.insert(0, order);
    await clearCart();

    _error = null;
    notifyListeners();
    return order;
  }
}
