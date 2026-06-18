import 'package:flutter/foundation.dart';
import '../data/local_storage_helper.dart';

enum AppUserRole { customer, mechanic }

class AppState extends ChangeNotifier {
  List<Map<String, dynamic>> _currentInventory = [];
  AppUserRole currentRole = AppUserRole.customer;
  bool _isInitialized = false;

  AppState() {
    _initializeInventory();
  }

  Future<void> _initializeInventory() async {
    final helper = LocalStorageHelper.instance;
    await helper.initDatabase();
    _currentInventory = await helper.getAllParts();
    _isInitialized = true;
    notifyListeners();
  }

  bool get isInitialized => _isInitialized;

  List<Map<String, dynamic>> get currentInventory => List.unmodifiable(_currentInventory);

  void setRole(AppUserRole r) {
    currentRole = r;
    notifyListeners();
  }

  Future<void> refreshInventory() async {
    await _initializeInventory();
  }

  /// Update quantity and availability for an item
  void updateQuantity(String id, int newQty) async {
    final helper = LocalStorageHelper.instance;
    await helper.updatePart(id, {'stockCount': newQty});
    
    final idx = _currentInventory.indexWhere((p) => p['id'] == id);
    if (idx == -1) return;
    _currentInventory[idx]['stockCount'] = newQty;
    notifyListeners();
  }

  /// Calculate total inventory valuation
  double calculateInventoryValuation() {
    double total = 0.0;
    for (final p in _currentInventory) {
      final price = (p['price'] ?? p['priceRetail'] ?? 0) as num;
      final stock = (p['stockCount'] ?? 0) as int;
      total += price * stock;
    }
    return total;
  }

  /// Get stock status counts
  Map<String, int> getStockStatusCounts() {
    int inStock = 0, lowStock = 0, outStock = 0;
    for (final p in _currentInventory) {
      final stock = (p['stockCount'] ?? 0) as int;
      if (stock > 4) inStock++;
      else if (stock > 0) lowStock++;
      else outStock++;
    }
    return {'inStock': inStock, 'lowStock': lowStock, 'outOfStock': outStock};
  }

  /// Simple search and category filter
  List<Map<String, dynamic>> queryInventory({String? query, String? category}) {
    var list = _currentInventory;
    
    if (category != null && category.isNotEmpty) {
      list = list.where((p) => (p['category'] ?? '').toString().toLowerCase() == category.toLowerCase()).toList();
    }
    
    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase();
      list = list.where((p) {
        final name = (p['name'] ?? '').toString().toLowerCase();
        final partNumber = (p['partNumber'] ?? '').toString().toLowerCase();
        return name.contains(q) || partNumber.contains(q);
      }).toList();
    }
    
    return list;
  }
}

