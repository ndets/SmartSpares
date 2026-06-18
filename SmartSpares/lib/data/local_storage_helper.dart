import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// LocalStorageHelper: Singleton pattern for web-compatible persistent local storage
/// Manages CRUD operations for automotive parts inventory using shared_preferences
class LocalStorageHelper {
  static const String _partStorageKey = 'parts_inventory';
  static const String _isInitializedKey = 'inventory_initialized';
  static const String _cartStorageKey = 'shopping_cart';
  static const String _ordersStorageKey = 'orders_history';

  static final LocalStorageHelper _instance = LocalStorageHelper._internal();

  late SharedPreferences _prefs;
  bool _initialized = false;

  LocalStorageHelper._internal();

  factory LocalStorageHelper() {
    return _instance;
  }

  static LocalStorageHelper get instance => _instance;

  /// Initialize the local storage database
  /// Seeds with 5 primary automotive categories on first launch
  Future<void> initDatabase() async {
    if (_initialized) return;

    _prefs = await SharedPreferences.getInstance();
    
    final isInitialized = _prefs.getBool(_isInitializedKey) ?? false;
    
    if (!isInitialized) {
      // Seed the database with 5 primary automotive categories
      final seedData = _generateSeedData();
      await _prefs.setString(_partStorageKey, jsonEncode(seedData));
      await _prefs.setBool(_isInitializedKey, true);
    }
    
    _initialized = true;
  }

  /// Generate seed data: 5 primary automotive categories with high-resolution Unsplash URLs
  List<Map<String, dynamic>> _generateSeedData() {
    return [
      {
        'id': 'engine-001',
        'name': 'Performance Engine Oil',
        'category': 'Engine',
        'price': 2500.0,
        'imageUrl': 'https://images.unsplash.com/photo-1619642751034-765dfdf7c58e?q=80&w=1200&fit=crop',
        'stockCount': 45,
        'partNumber': 'ENG-OIL-001',
        'priceRetail': 2500.0,
        'priceMechanic': 2000.0,
        'description': 'Synthetic performance engine oil for superior engine protection.',
        'compatibility': ['Toyota Camry', 'Honda Civic', 'Nissan Altima'],
      },
      {
        'id': 'brakes-001',
        'name': 'Premium Brake Pads',
        'category': 'Brakes',
        'price': 4200.0,
        'imageUrl': 'https://images.unsplash.com/photo-1612462551868-fba9670d4462?q=80&w=1200&fit=crop',
        'stockCount': 38,
        'partNumber': 'BRK-PAD-001',
        'priceRetail': 4200.0,
        'priceMechanic': 3500.0,
        'description': 'High-performance ceramic brake pads for smooth stopping.',
        'compatibility': ['Toyota Corolla', 'Honda Accord', 'Mazda 3'],
      },
      {
        'id': 'suspension-001',
        'name': 'Suspension Coil Spring',
        'category': 'Suspension',
        'price': 5800.0,
        'imageUrl': 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?q=80&w=1200&fit=crop',
        'stockCount': 22,
        'partNumber': 'SUS-SPRING-001',
        'priceRetail': 5800.0,
        'priceMechanic': 4800.0,
        'description': 'OEM-quality suspension coil spring with precise load handling.',
        'compatibility': ['Toyota Highlander', 'Honda CR-V', 'Subaru Outback'],
      },
      {
        'id': 'electrical-001',
        'name': 'Car Battery 12V',
        'category': 'Electrical',
        'price': 6500.0,
        'imageUrl': 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?q=80&w=1200&fit=crop',
        'stockCount': 30,
        'partNumber': 'ELEC-BATT-001',
        'priceRetail': 6500.0,
        'priceMechanic': 5500.0,
        'description': 'High-capacity 12V car battery with 3-year warranty.',
        'compatibility': ['All 12V Vehicles'],
      },
      {
        'id': 'accessories-001',
        'name': 'Car Air Filter Kit',
        'category': 'Accessories',
        'price': 1800.0,
        'imageUrl': 'https://images.unsplash.com/photo-1617469165786-8007eda3caa7?q=80&w=1200&fit=crop',
        'stockCount': 65,
        'partNumber': 'ACC-FILTER-001',
        'priceRetail': 1800.0,
        'priceMechanic': 1400.0,
        'description': 'Complete air filter kit for improved engine airflow.',
        'compatibility': ['Toyota Fielder', 'Nissan Note', 'Mazda Demio'],
      },
    ];
  }

  /// Create (Insert): Add a new part to the inventory
  Future<void> insertPart(Map<String, dynamic> part) async {
    if (!_initialized) await initDatabase();

    final parts = await getAllParts();
    parts.add(part);
    await _prefs.setString(_partStorageKey, jsonEncode(parts));
  }

  /// Read (Retrieve): Get all parts from local storage
  Future<List<Map<String, dynamic>>> getAllParts() async {
    if (!_initialized) await initDatabase();

    try {
      final jsonString = _prefs.getString(_partStorageKey);
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      
      final decoded = jsonDecode(jsonString);
      if (decoded is List) {
        return List<Map<String, dynamic>>.from(
          decoded.map((item) => Map<String, dynamic>.from(item as Map))
        );
      }
      return [];
    } catch (e) {
      print('Error reading parts from local storage: $e');
      return [];
    }
  }

  /// Read (Retrieve): Get parts by category
  Future<List<Map<String, dynamic>>> getPartsByCategory(String category) async {
    final parts = await getAllParts();
    return parts.where((part) => part['category'] == category).toList();
  }

  /// Read (Retrieve): Get a single part by ID
  Future<Map<String, dynamic>?> getPartById(String id) async {
    final parts = await getAllParts();
    try {
      return parts.firstWhere((part) => part['id'] == id);
    } catch (e) {
      return null;
    }
  }

  /// Update: Modify a specific part record
  Future<bool> updatePart(String id, Map<String, dynamic> updatedFields) async {
    if (!_initialized) await initDatabase();

    final parts = await getAllParts();
    int partIndex = parts.indexWhere((part) => part['id'] == id);
    
    if (partIndex == -1) {
      print('Part with id $id not found');
      return false;
    }

    // Merge updated fields with existing part data
    parts[partIndex] = {...parts[partIndex], ...updatedFields};
    await _prefs.setString(_partStorageKey, jsonEncode(parts));
    return true;
  }

  /// Delete: Remove a spare part record from inventory
  Future<bool> deletePart(String id) async {
    if (!_initialized) await initDatabase();

    final parts = await getAllParts();
    final initialLength = parts.length;
    
    parts.removeWhere((part) => part['id'] == id);
    
    if (parts.length == initialLength) {
      print('Part with id $id not found');
      return false;
    }

    await _prefs.setString(_partStorageKey, jsonEncode(parts));
    return true;
  }

  /// Search: Find parts matching search criteria
  Future<List<Map<String, dynamic>>> searchParts(String query) async {
    final parts = await getAllParts();
    final lowerQuery = query.toLowerCase();
    
    return parts.where((part) {
      final name = (part['name'] ?? '').toString().toLowerCase();
      final category = (part['category'] ?? '').toString().toLowerCase();
      final partNumber = (part['partNumber'] ?? '').toString().toLowerCase();
      
      return name.contains(lowerQuery) || 
             category.contains(lowerQuery) || 
             partNumber.contains(lowerQuery);
    }).toList();
  }

  /// Clear all inventory data (useful for testing)
  Future<void> clearAll() async {
    await _prefs.remove(_partStorageKey);
    await _prefs.remove(_isInitializedKey);
    _initialized = false;
  }

  /// Cart: get saved cart items
  Future<List<Map<String, dynamic>>> getCartItems() async {
    if (!_initialized) await initDatabase();

    try {
      final jsonString = _prefs.getString(_cartStorageKey);
      if (jsonString == null || jsonString.isEmpty) return [];

      final decoded = jsonDecode(jsonString);
      if (decoded is List) {
        return List<Map<String, dynamic>>.from(
          decoded.map((item) => Map<String, dynamic>.from(item as Map)),
        );
      }
      return [];
    } catch (e) {
      print('Error reading cart from local storage: $e');
      return [];
    }
  }

  /// Cart: persist cart items
  Future<void> saveCartItems(List<Map<String, dynamic>> items) async {
    if (!_initialized) await initDatabase();
    await _prefs.setString(_cartStorageKey, jsonEncode(items));
  }

  /// Cart: clear all cart items
  Future<void> clearCart() async {
    if (!_initialized) await initDatabase();
    await _prefs.remove(_cartStorageKey);
  }

  /// Orders: get order history
  Future<List<Map<String, dynamic>>> getOrders() async {
    if (!_initialized) await initDatabase();

    try {
      final jsonString = _prefs.getString(_ordersStorageKey);
      if (jsonString == null || jsonString.isEmpty) return [];

      final decoded = jsonDecode(jsonString);
      if (decoded is List) {
        return List<Map<String, dynamic>>.from(
          decoded.map((item) => Map<String, dynamic>.from(item as Map)),
        );
      }
      return [];
    } catch (e) {
      print('Error reading orders from local storage: $e');
      return [];
    }
  }

  /// Orders: append a new order
  Future<void> saveOrder(Map<String, dynamic> order) async {
    if (!_initialized) await initDatabase();

    final orders = await getOrders();
    orders.insert(0, order);
    await _prefs.setString(_ordersStorageKey, jsonEncode(orders));
  }

  /// Get inventory statistics
  Future<Map<String, dynamic>> getInventoryStats() async {
    final parts = await getAllParts();
    
    int totalItems = 0;
    double totalValue = 0;
    Map<String, int> categoryCount = {};

    for (var part in parts) {
      totalItems += (part['stockCount'] as int? ?? 0);
      totalValue += (part['price'] as num? ?? 0).toDouble();
      
      final category = part['category'] as String? ?? 'Unknown';
      categoryCount[category] = (categoryCount[category] ?? 0) + 1;
    }

    return {
      'totalParts': parts.length,
      'totalItems': totalItems,
      'totalValue': totalValue,
      'categoryCount': categoryCount,
      'lastUpdated': DateTime.now().toIso8601String(),
    };
  }
}
