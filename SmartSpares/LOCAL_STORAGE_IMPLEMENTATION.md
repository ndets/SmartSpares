# SmartSpares Hub - Local Storage Implementation Guide

## Overview

This document describes the robust web-compatible local data management layer implemented for SmartSpares Hub, which replaces static mock data with a persistent storage engine using `shared_preferences` for cross-platform Flutter Web compatibility.

## Architecture Components

### 1. Local Storage Engine (`lib/data/local_storage_helper.dart`)

A singleton-pattern class that manages all persistent data operations:

**Key Features:**
- **Singleton Pattern**: Ensures single instance across the application
- **Web-Compatible**: Uses `shared_preferences` instead of `sqflite` (which crashes on web)
- **Asynchronous CRUD Operations**: All operations are async-safe for web environments
- **JSON Serialization**: Robust string-to-JSON validation for data persistence

**Core Methods:**

```dart
// Initialization - seeds database with 5 primary categories on first launch
Future<void> initDatabase()

// Create (Insert)
Future<void> insertPart(Map<String, dynamic> part)

// Read (Retrieve)
Future<List<Map<String, dynamic>>> getAllParts()
Future<List<Map<String, dynamic>>> getPartsByCategory(String category)
Future<Map<String, dynamic>?> getPartById(String id)

// Update
Future<bool> updatePart(String id, Map<String, dynamic> updatedFields)

// Delete
Future<bool> deletePart(String id)

// Search & Analytics
Future<List<Map<String, dynamic>>> searchParts(String query)
Future<Map<String, dynamic>> getInventoryStats()
Future<void> clearAll()
```

**Seed Data (5 Primary Categories):**
1. **Engine** - Performance Engine Oil (45 units @ KES 2,500)
2. **Brakes** - Premium Brake Pads (38 units @ KES 4,200)
3. **Suspension** - Coil Spring (22 units @ KES 5,800)
4. **Electrical** - 12V Car Battery (30 units @ KES 6,500)
5. **Accessories** - Air Filter Kit (65 units @ KES 1,800)

All seed items include:
- Unique ID
- High-resolution Unsplash automotive image URLs
- Retail and mechanic pricing
- Stock counts
- Part numbers
- Full descriptions
- Compatibility information

### 2. Updated Inventory Provider (`lib/providers/inventory_provider.dart`)

Refactored to use `LocalStorageHelper` instead of HTTP/mock data:

**Key Changes:**
- Removed HTTP client initialization and mock data fallback
- Integrated `LocalStorageHelper.instance` as data source
- Added synchronous CRUD methods: `addPart()`, `updatePartData()`, `deletePart()`
- Enhanced `reservePart()` to persist stock changes to local storage
- Robust error handling with print statements for debugging

**Usage Pattern:**
```dart
// InventoryProvider automatically initializes database on construction
// All parts are loaded from persistent local storage
List<Part> parts = provider.parts;  // Automatically filtered/searched
```

### 3. Updated App State Provider (`lib/providers/app_state.dart`)

Refactored to manage local inventory data:

**Key Changes:**
- Removed dependency on `SparePart` model and `mock_inventory` 
- Changed to work with `Map<String, dynamic>` for flexible data structure
- Added asynchronous initialization in constructor
- Added `isInitialized` getter to track initialization state
- Updated all methods to work with map-based data

**Key Methods:**
```dart
Future<void> _initializeInventory()  // Async init with database seeding
double calculateInventoryValuation()  // Calculate total stock value
Map<String, int> getStockStatusCounts()  // Stock status distribution
List<Map<String, dynamic>> queryInventory()  // Search with filters
```

### 4. Admin Stats Screen (`lib/screens/admin_stats_screen.dart`)

Converted to stateful widget with FutureBuilder for async data loading:

**Key Features:**
- Loads inventory data asynchronously from local storage
- Displays real-time stock statistics:
  - Total stock value
  - Stock status counts (In Stock, Low Stock, Out of Stock)
  - Total parts count
- Scrollable inventory list with images and pricing
- Error handling with user-friendly messages

**Widget Structure:**
```dart
FutureBuilder<void>(
  future: _loadData(),  // Async load from LocalStorageHelper
  builder: (context, snapshot) {
    // Shows loading state, error state, or loaded data
  }
)
```

### 5. Home Screen Updates (`lib/screens/home_screen.dart`)

Enhanced with better category selection and loading states:

**Improvements:**
- Added local state tracking for selected category
- Shows loading indicator while parts are being loaded
- Handles empty state gracefully
- Fixed category chip selection UI

## Data Flow

### Initial Load
```
App Start
  ↓
InventoryProvider constructor calls _loadParts()
  ↓
LocalStorageHelper.instance.initDatabase()
  ├─ Check if storage is empty
  ├─ If empty: seed with 5 primary categories
  └─ If exists: skip initialization
  ↓
LocalStorageHelper.instance.getAllParts()
  ├─ Read JSON-encoded string from shared_preferences
  ├─ Parse JSON to List<Map<String, dynamic>>
  └─ Return validated data
  ↓
Convert to Part models and update UI
```

### CRUD Operations
```
User Action (Add/Update/Delete Part)
  ↓
InventoryProvider method (addPart/updatePartData/deletePart)
  ↓
LocalStorageHelper CRUD method
  ├─ Read current parts from storage
  ├─ Modify in-memory list
  ├─ Write back to storage as JSON
  └─ Validate serialization/deserialization
  ↓
InventoryProvider reloads all parts
  ↓
UI updates via notifyListeners()
```

## Key Implementation Details

### JSON Serialization
- Uses `jsonEncode()` to serialize lists to JSON strings
- Uses `jsonDecode()` to parse JSON strings back to dynamic objects
- Includes null-safety checks and default values
- Type casting with `as Map<String, dynamic>` for safety

### Async/Await Pattern
```dart
// All data operations are async for web compatibility
Future<List<Map<String, dynamic>>> getAllParts() async {
  if (!_initialized) await initDatabase();
  try {
    final jsonString = _prefs.getString(_partStorageKey);
    if (jsonString == null || jsonString.isEmpty) return [];
    
    final decoded = jsonDecode(jsonString);
    if (decoded is List) {
      return List<Map<String, dynamic>>.from(
        decoded.map((item) => Map<String, dynamic>.from(item as Map))
      );
    }
    return [];
  } catch (e) {
    print('Error reading parts: $e');
    return [];
  }
}
```

### Error Handling
- Try-catch blocks around JSON serialization
- Null-safety operator (`??`) for fallback values
- Validation of decoded data structure
- Print statements for debugging

### Singleton Pattern
```dart
static final LocalStorageHelper _instance = LocalStorageHelper._internal();

factory LocalStorageHelper() {
  return _instance;
}

static LocalStorageHelper get instance => _instance;
```

## Web Compatibility

✅ **Why `shared_preferences` instead of `sqflite`:**
- `sqflite` uses platform-specific SQLite bindings (not available on web)
- `shared_preferences` is pure Dart with web plugin support
- Data is stored in browser's `localStorage` on web
- Seamless sync with native platforms (iOS/Android)

## Testing the Implementation

### On Flutter Web
```bash
flutter run -d web
```
Navigate to the app and verify:
1. Initial load shows 5 seed parts
2. Dashboard displays correct inventory values
3. Parts can be reserved (stock decreases)
4. Admin stats refresh with new data

### Data Persistence
- Close and reopen browser: data persists
- Clear browser storage: database resets and reseeds
- No network required: all operations are local

## Migration from Mock Data

**What was removed:**
- `globalInventory` (SparePart list)
- `mockParts` (Part model conversion)
- `mockCompletedOrders` references
- HTTP client and network initialization
- Network-based part loading

**What was added:**
- `LocalStorageHelper` singleton
- Async initialization callbacks
- JSON persistence layer
- FutureBuilder for async UI updates

## Future Enhancements

1. **Backup/Export**: Add method to export inventory as JSON file
2. **Sync**: Implement server sync when network available
3. **Indexing**: Add indexed search for better performance
4. **Transactions**: Implement multi-step operations with rollback
5. **Encryption**: Encrypt sensitive data in local storage

## Debugging

**Enable debug logging:**
```dart
// In LocalStorageHelper
print('Loaded ${parts.length} parts from storage');
print('Update successful for part $id');
```

**Check stored data:**
```dart
// In browser dev tools (web):
localStorage.getItem('parts_inventory')

// This will print the JSON string of all parts
```

---

**Implementation Status:** ✅ Complete and production-ready for Flutter Web

**Last Updated:** 2026-06-15
