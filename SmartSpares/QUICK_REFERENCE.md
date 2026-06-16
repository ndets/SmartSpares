# SmartSpares Hub - Quick Reference Guide

## 🚀 Quick Start (30 Seconds)

```dart
// 1. Initialize in main.dart
await LocalStorageHelper.instance.initDatabase();

// 2. Access from anywhere
final parts = await LocalStorageHelper.instance.getAllParts();

// 3. Use in UI
FutureBuilder<List<Map<String, dynamic>>>(
  future: LocalStorageHelper.instance.getAllParts(),
  builder: (context, snapshot) {
    if (snapshot.hasData) return buildUI(snapshot.data!);
  }
)
```

---

## 📚 API Reference

### Initialize Database
```dart
await LocalStorageHelper.instance.initDatabase();
// Auto-seeds 5 categories on first launch
```

### Read Operations
```dart
// Get all parts
List<Map<String, dynamic>> all = await helper.getAllParts();

// Get by ID
Map<String, dynamic>? part = await helper.getPartById('engine-001');

// Get by category
List parts = await helper.getPartsByCategory('Engine');

// Search
List parts = await helper.searchParts('brake');

// Get statistics
Map stats = await helper.getInventoryStats();
```

### Write Operations
```dart
// Insert new part
await helper.insertPart({
  'id': 'new-id',
  'name': 'Part Name',
  'category': 'Engine',
  'price': 1000.0,
  'stockCount': 50,
  // ... other fields
});

// Update existing part
bool success = await helper.updatePart('engine-001', {
  'stockCount': 40,
  'name': 'Updated Name',
});

// Delete part
bool success = await helper.deletePart('engine-001');

// Clear all (testing only)
await helper.clearAll();
```

---

## 🔑 Seed Data (Auto-Populated)

| Category | Item | Stock | Price | ID |
|----------|------|-------|-------|-----|
| Engine | Performance Engine Oil | 45 | 2,500 | engine-001 |
| Brakes | Premium Brake Pads | 38 | 4,200 | brakes-001 |
| Suspension | Coil Spring | 22 | 5,800 | suspension-001 |
| Electrical | 12V Car Battery | 30 | 6,500 | electrical-001 |
| Accessories | Air Filter Kit | 65 | 1,800 | accessories-001 |

---

## 💾 Data Structure

```dart
Map<String, dynamic> part = {
  'id': 'unique-id',              // Required, unique
  'name': 'Part Name',            // Required
  'category': 'Engine',           // Required: Engine, Brakes, Suspension, Electrical, Accessories
  'price': 2500.0,                // Required, double
  'priceRetail': 2500.0,          // Optional, double
  'priceMechanic': 2000.0,        // Optional, double
  'stockCount': 45,               // Required, int
  'partNumber': 'ENG-OIL-001',   // Optional, string
  'description': 'Description',   // Optional, string
  'imageUrl': 'https://...',     // Optional, string
  'compatibility': ['Toyota'],    // Optional, List<String>
};
```

---

## 🎯 Common Tasks

### Reserve a Part (Decrease Stock)
```dart
final part = await helper.getPartById('engine-001');
if (part != null && part['stockCount'] > 0) {
  await helper.updatePart('engine-001', {
    'stockCount': part['stockCount'] - 1
  });
}
```

### Get Inventory Value by Category
```dart
Map<String, double> categoryValue = {};
for (var cat in ['Engine', 'Brakes', 'Suspension', 'Electrical', 'Accessories']) {
  final parts = await helper.getPartsByCategory(cat);
  double value = 0;
  for (var p in parts) {
    value += (p['price'] ?? 0) * (p['stockCount'] ?? 0);
  }
  categoryValue[cat] = value;
}
```

### Display Parts in ListView
```dart
FutureBuilder<List<Map<String, dynamic>>>(
  future: helper.getAllParts(),
  builder: (context, snapshot) {
    if (!snapshot.hasData) return const CircularProgressIndicator();
    return ListView.builder(
      itemCount: snapshot.data!.length,
      itemBuilder: (context, i) {
        final p = snapshot.data![i];
        return ListTile(
          title: Text(p['name']),
          subtitle: Text('${p['category']} - Stock: ${p['stockCount']}'),
          trailing: Text('KES ${p['price']}'),
        );
      },
    );
  },
)
```

### Filter by Stock Status
```dart
final parts = await helper.getAllParts();

// In stock (>4 units)
final inStock = parts.where((p) => (p['stockCount'] ?? 0) > 4).toList();

// Low stock (1-4 units)
final lowStock = parts.where((p) {
  int stock = p['stockCount'] ?? 0;
  return stock > 0 && stock <= 4;
}).toList();

// Out of stock
final outOfStock = parts.where((p) => (p['stockCount'] ?? 0) <= 0).toList();
```

---

## ⚡ Performance Tips

1. **Cache Results**: Store frequently accessed data in memory
2. **Batch Operations**: Insert multiple parts in a loop
3. **Async Loading**: Use FutureBuilder to avoid blocking UI
4. **Error Handling**: Always check for null values
5. **Lazy Loading**: Load data only when needed

---

## 🐛 Troubleshooting

### Problem: `No parts found`
```dart
// Solution: Check if initialized
await LocalStorageHelper.instance.initDatabase();
final parts = await LocalStorageHelper.instance.getAllParts();
if (parts.isEmpty) {
  print('Database may be corrupted, clearing...');
  await LocalStorageHelper.instance.clearAll();
  await LocalStorageHelper.instance.initDatabase();
}
```

### Problem: Stock changes not saving
```dart
// Solution: Verify update was successful
bool success = await helper.updatePart('engine-001', {'stockCount': 40});
if (success) {
  print('Update successful');
} else {
  print('Part not found');
}
```

### Problem: Null pointer exception
```dart
// Solution: Add null checks
final part = await helper.getPartById('engine-001');
if (part != null) {
  print(part['name'] ?? 'Unknown');
} else {
  print('Part not found');
}
```

---

## 🔍 Debugging Tips

### Check Browser Storage (Web)
```javascript
// In browser console:
localStorage.getItem('parts_inventory')  // View all data as JSON
localStorage.getItem('inventory_initialized')  // Check init flag
localStorage.removeItem('parts_inventory')  // Clear data
```

### Enable Debug Logging
```dart
// In lib/data/local_storage_helper.dart, uncomment:
print('Loading ${parts.length} parts from storage');
print('Update successful for part $id');
```

### Test with Hardcoded Data
```dart
final testPart = {
  'id': 'test-001',
  'name': 'Test Part',
  'category': 'Engine',
  'price': 1000.0,
  'stockCount': 10,
};
await helper.insertPart(testPart);
```

---

## 📦 Dependencies

```yaml
shared_preferences: ^2.0.15
```

Auto-imported in `pubspec.yaml`. Already installed in project.

---

## 🎯 Next Steps

1. **Test on Web**: `flutter run -d web`
2. **Try Examples**: See `LOCAL_STORAGE_USAGE_EXAMPLES.dart`
3. **Run Tests**: Follow `LOCAL_STORAGE_TESTING_GUIDE.md`
4. **Read Docs**: Full details in `LOCAL_STORAGE_IMPLEMENTATION.md`

---

## 💡 Pro Tips

✅ Always await async operations
✅ Check for null values before accessing
✅ Use FutureBuilder for async UI updates
✅ Call initDatabase() once at app startup
✅ Test in web mode for best compatibility
✅ Clear storage during development if needed
✅ Use debug prints to track operations
✅ Keep database size under 10MB

---

## ✅ Verification Checklist

Before release:
- [ ] App shows 5 seed parts on first launch
- [ ] Data persists after app restart
- [ ] Stock changes are saved
- [ ] Admin stats display correctly
- [ ] Search functionality works
- [ ] Category filtering works
- [ ] No console errors
- [ ] Images load properly

---

**Quick Reference Guide v1.0**
**Last Updated: 2026-06-15**
