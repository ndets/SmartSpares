import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../models/part.dart';
import '../data/local_storage_helper.dart';

enum UserRole { customer, mechanic }

class InventoryProvider extends ChangeNotifier {
  List<Part> _parts = [];
  UserRole _role = UserRole.customer;
  String _query = '';
  String? _categoryFilter;
  bool _isLoading = false;
  String? _error;
  
  final LocalStorageHelper _storageHelper = LocalStorageHelper.instance;

  InventoryProvider() {
    _loadParts();
  }

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load parts from local storage using LocalStorageHelper
  Future<void> _loadParts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      // Initialize database on first load
      await _storageHelper.initDatabase();
      
      // Fetch all parts from local storage
      final partsData = await _storageHelper.getAllParts();
      
      _parts = partsData.map((item) => Part(
        id: item['id'] ?? '',
        name: item['name'] ?? '',
        partNumber: item['partNumber'] ?? '',
        category: item['category'] ?? '',
        compatibility: List<String>.from(item['compatibility'] ?? []),
        priceRetail: double.parse(item['priceRetail']?.toString() ?? '0'),
        priceMechanic: double.parse(item['priceMechanic']?.toString() ?? '0'),
        stockCount: item['stockCount'] ?? 0,
        description: item['description'] ?? '',
        imageUrl: item['imageUrl'] ?? '',
      )).toList();
      
      _error = null;
    } catch (e) {
      _error = 'Failed to load inventory: $e';
      print('InventoryProvider Error: $_error');
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> reload() => _loadParts();

  List<Part> get parts {
    var list = _parts;
    if (_categoryFilter != null) {
      list = list.where((p) => p.category == _categoryFilter).toList();
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list.where((p) => p.name.toLowerCase().contains(q) || p.partNumber.toLowerCase().contains(q) || p.compatibility.any((c) => c.toLowerCase().contains(q))).toList();
    }
    return list;
  }

  UserRole get role => _role;

  void toggleRole(UserRole newRole) {
    _role = newRole;
    notifyListeners();
  }

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  void setCategory(String? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  Part? findById(String id) => _parts.firstWhere((p) => p.id == id, orElse: () => null as Part);

  String availabilityLabel(Part p) {
    if (p.stockCount <= 0) return 'Out of Stock';
    if (p.stockCount < 5) return 'Low Stock';
    return 'In Stock';
  }

  Future<void> reservePart(String id) async {
    try {
      final part = _parts.firstWhere((p) => p.id == id, orElse: () => throw Exception('Part not found'));
      
      if (part.stockCount > 0) {
        // Update stock in local storage
        await _storageHelper.updatePart(id, {'stockCount': part.stockCount - 1});
        
        // Update in-memory state
        part.stockCount -= 1;
        notifyListeners();
      } else {
        _error = 'Part is out of stock';
      }
    } catch (e) {
      _error = e.toString();
      print('Reserve Part Error: $_error');
    }
  }

  /// Add a new part to inventory
  Future<void> addPart(Map<String, dynamic> partData) async {
    try {
      await _storageHelper.insertPart(partData);
      await _loadParts(); // Reload to refresh UI
    } catch (e) {
      _error = e.toString();
      print('Add Part Error: $_error');
    }
  }

  /// Update an existing part
  Future<void> updatePartData(String id, Map<String, dynamic> updates) async {
    try {
      await _storageHelper.updatePart(id, updates);
      await _loadParts(); // Reload to refresh UI
    } catch (e) {
      _error = e.toString();
      print('Update Part Error: $_error');
    }
  }

  /// Delete a part from inventory
  Future<void> deletePart(String id) async {
    try {
      await _storageHelper.deletePart(id);
      await _loadParts(); // Reload to refresh UI
    } catch (e) {
      _error = e.toString();
      print('Delete Part Error: $_error');
    }
  }

}

