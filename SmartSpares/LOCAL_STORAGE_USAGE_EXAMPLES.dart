// SMARTSPARES HUB - LOCAL STORAGE USAGE EXAMPLES
// This file demonstrates how to use the LocalStorageHelper throughout the app

import 'package:flutter/material.dart';
import 'lib/data/local_storage_helper.dart';

// ==============================================================================
// EXAMPLE 1: BASIC INITIALIZATION AND READING DATA
// ==============================================================================
void example1_InitializeAndRead() async {
  final helper = LocalStorageHelper.instance;
  
  // Initialize database (auto-seeds on first launch)
  await helper.initDatabase();
  
  // Get all parts
  final allParts = await helper.getAllParts();
  print('Total parts: ${allParts.length}');
  
  for (var part in allParts) {
    print('${part['name']} - ${part['category']} (Stock: ${part['stockCount']})');
  }
}

// ==============================================================================
// EXAMPLE 2: CATEGORY FILTERING
// ==============================================================================
void example2_FilterByCategory() async {
  final helper = LocalStorageHelper.instance;
  
  // Get parts by specific category
  final engineParts = await helper.getPartsByCategory('Engine');
  final brakeParts = await helper.getPartsByCategory('Brakes');
  
  print('Engine parts: ${engineParts.length}');
  print('Brake parts: ${brakeParts.length}');
}

// ==============================================================================
// EXAMPLE 3: INSERT NEW PART
// ==============================================================================
void example3_InsertNewPart() async {
  final helper = LocalStorageHelper.instance;
  
  // Create a new part
  final newPart = {
    'id': 'acc-002',
    'name': 'Windshield Wipers',
    'category': 'Accessories',
    'price': 1200.0,
    'priceRetail': 1200.0,
    'priceMechanic': 1000.0,
    'imageUrl': 'https://images.unsplash.com/photo-...',
    'stockCount': 50,
    'partNumber': 'ACC-WIPER-002',
    'description': 'Premium windshield wiper blades',
    'compatibility': ['Universal'],
  };
  
  // Insert into storage
  await helper.insertPart(newPart);
  
  // Verify insertion
  final allParts = await helper.getAllParts();
  print('Total parts after insert: ${allParts.length}');
}

// ==============================================================================
// EXAMPLE 4: UPDATE EXISTING PART
// ==============================================================================
void example4_UpdatePart() async {
  final helper = LocalStorageHelper.instance;
  
  // Update stock count for a part
  bool success = await helper.updatePart('engine-001', {
    'stockCount': 30,  // Reduce from 45 to 30
    'name': 'Premium Engine Oil',  // Update name
  });
  
  if (success) {
    print('Part updated successfully');
    
    // Fetch updated part
    final updated = await helper.getPartById('engine-001');
    print('New stock: ${updated?['stockCount']}');
  }
}

// ==============================================================================
// EXAMPLE 5: DELETE A PART
// ==============================================================================
void example5_DeletePart() async {
  final helper = LocalStorageHelper.instance;
  
  // Delete a part from inventory
  bool deleted = await helper.deletePart('acc-002');
  
  if (deleted) {
    print('Part deleted successfully');
  } else {
    print('Part not found');
  }
}

// ==============================================================================
// EXAMPLE 6: SEARCH FUNCTIONALITY
// ==============================================================================
void example6_SearchParts() async {
  final helper = LocalStorageHelper.instance;
  
  // Search for parts by name or part number
  final results = await helper.searchParts('engine');
  
  print('Search results for "engine": ${results.length}');
  for (var part in results) {
    print('  - ${part['name']}');
  }
}

// ==============================================================================
// EXAMPLE 7: GET INVENTORY STATISTICS
// ==============================================================================
void example7_GetStats() async {
  final helper = LocalStorageHelper.instance;
  
  final stats = await helper.getInventoryStats();
  
  print('Total Parts: ${stats['totalParts']}');
  print('Total Items: ${stats['totalItems']}');
  print('Total Value: KES ${stats['totalValue']}');
  print('Category Breakdown: ${stats['categoryCount']}');
  print('Last Updated: ${stats['lastUpdated']}');
}

// ==============================================================================
// EXAMPLE 8: USING IN INVENTORY PROVIDER
// ==============================================================================
class ExampleInventoryProvider {
  final LocalStorageHelper _helper = LocalStorageHelper.instance;
  
  Future<void> loadInventory() async {
    await _helper.initDatabase();
    final parts = await _helper.getAllParts();
    // Update UI with parts
  }
  
  Future<void> reservePart(String partId) async {
    final part = await _helper.getPartById(partId);
    if (part != null && part['stockCount'] > 0) {
      await _helper.updatePart(partId, {
        'stockCount': part['stockCount'] - 1
      });
      // Notify listeners
    }
  }
  
  Future<void> addNewPart(String name, String category, double price, int stock) async {
    final newPart = {
      'id': 'new-${DateTime.now().millisecondsSinceEpoch}',
      'name': name,
      'category': category,
      'price': price,
      'stockCount': stock,
      // ... other fields
    };
    await _helper.insertPart(newPart);
  }
}

// ==============================================================================
// EXAMPLE 9: USING IN WIDGET WITH FUTUREBUILDER
// ==============================================================================
class ExampleInventoryWidget extends StatelessWidget {
  const ExampleInventoryWidget({super.key});
  
  Future<List<Map<String, dynamic>>> _loadParts() async {
    final helper = LocalStorageHelper.instance;
    await helper.initDatabase();
    return helper.getAllParts();
  }
  
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _loadParts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        
        final parts = snapshot.data ?? [];
        
        return ListView.builder(
          itemCount: parts.length,
          itemBuilder: (context, index) {
            final part = parts[index];
            return ListTile(
              title: Text(part['name']),
              subtitle: Text('${part['category']} - Stock: ${part['stockCount']}'),
              trailing: Text('KES ${part['price']}'),
            );
          },
        );
      },
    );
  }
}

// ==============================================================================
// EXAMPLE 10: CATEGORY-BASED DASHBOARD
// ==============================================================================
void example10_CategoryDashboard() async {
  final helper = LocalStorageHelper.instance;
  
  const categories = ['Engine', 'Brakes', 'Suspension', 'Electrical', 'Accessories'];
  
  Map<String, Map<String, dynamic>> categoryStats = {};
  
  for (final category in categories) {
    final parts = await helper.getPartsByCategory(category);
    
    int totalStock = 0;
    double totalValue = 0;
    
    for (var part in parts) {
      totalStock += (part['stockCount'] as int? ?? 0);
      totalValue += (part['price'] as num? ?? 0).toDouble();
    }
    
    categoryStats[category] = {
      'count': parts.length,
      'totalStock': totalStock,
      'totalValue': totalValue,
    };
  }
  
  // Print dashboard
  categoryStats.forEach((category, stats) {
    print('$category: ${stats['count']} parts, ${stats['totalStock']} units, KES ${stats['totalValue']}');
  });
}

// ==============================================================================
// EXAMPLE 11: ERROR HANDLING PATTERN
// ==============================================================================
Future<void> example11_ErrorHandling() async {
  try {
    final helper = LocalStorageHelper.instance;
    await helper.initDatabase();
    
    // Try to get a part that might not exist
    final part = await helper.getPartById('nonexistent-id');
    
    if (part == null) {
      print('Part not found');
    } else {
      print('Found: ${part['name']}');
    }
    
    // Try to update with validation
    bool updated = await helper.updatePart('engine-001', {
      'stockCount': 100,
    });
    
    if (!updated) {
      print('Update failed - part not found');
    }
    
  } catch (e) {
    print('Error: $e');
  }
}

// ==============================================================================
// EXAMPLE 12: RESET/CLEAR DATABASE (FOR TESTING)
// ==============================================================================
void example12_ResetDatabase() async {
  final helper = LocalStorageHelper.instance;
  
  // Clear all data - useful for testing or troubleshooting
  await helper.clearAll();
  
  print('Database cleared - will reseed on next init');
  
  // Reinitialize to get fresh seed data
  await helper.initDatabase();
  
  final parts = await helper.getAllParts();
  print('Fresh seed data loaded: ${parts.length} parts');
}

// ==============================================================================
// USAGE IN MAIN APP INITIALIZATION
// ==============================================================================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize local storage on app startup
  await LocalStorageHelper.instance.initDatabase();
  
  // Now safe to use anywhere in the app:
  // LocalStorageHelper.instance.getAllParts()
  // LocalStorageHelper.instance.insertPart(...)
  // etc.
  
  runApp(const SmartSparesApp());
}
