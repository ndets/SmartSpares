# SmartSpares Hub - Local Storage Testing Guide

## Quick Start Testing

### Test 1: Initial App Load (Seeding)
**Expected Behavior:** First launch automatically seeds 5 categories
1. Clear app data/browser storage
2. Run `flutter run -d web`
3. **Verify:** Dashboard shows 5 parts with correct names and prices:
   - Engine: Performance Engine Oil (KES 2,500)
   - Brakes: Premium Brake Pads (KES 4,200)
   - Suspension: Coil Spring (KES 5,800)
   - Electrical: 12V Car Battery (KES 6,500)
   - Accessories: Air Filter Kit (KES 1,800)

### Test 2: Data Persistence
**Expected Behavior:** Data survives app restart
1. Load app (see Test 1)
2. Navigate through the app
3. Close browser/app completely
4. Reopen app
5. **Verify:** Same 5 parts are displayed (not re-seeded)

### Test 3: Stock Management
**Expected Behavior:** Reserving parts decreases stock
1. Load app with seed data
2. Tap on a part (e.g., Engine Oil showing 45 units)
3. Reserve/Purchase the part
4. **Verify:** Stock count decreases to 44
5. Close and reopen app
6. **Verify:** Stock remains 44 (persisted)

### Test 4: Admin Dashboard
**Expected Behavior:** Shows correct inventory statistics
1. Login as Mechanic role
2. Go to Admin Stats Screen
3. **Verify** Dashboard Shows:
   - Total Stock Value: KES 107,000 (45×2500 + 38×4200 + 22×5800 + 30×6500 + 65×1800)
   - Stock Status: All 5 parts show correct quantities
   - Part List: All items display with images, prices, categories

### Test 5: Category Filtering
**Expected Behavior:** Filter parts by category
1. Go to Home Screen
2. Click "Engine" category chip
3. **Verify:** Navigation to ProductListScreen showing only Engine parts
4. Go back and select "Brakes"
5. **Verify:** Shows only Brake parts

### Test 6: Search Functionality
**Expected Behavior:** Search finds parts by name or category
1. Go to Home Screen
2. Type "engine" in search box
3. **Verify:** Shows Engine parts in featured list
4. Type "pads"
5. **Verify:** Shows Premium Brake Pads

### Test 7: Data Consistency
**Expected Behavior:** All providers use same data
1. Load InventoryProvider parts list
2. Simultaneously check AppState currentInventory
3. Check AdminStatsScreen data
4. **Verify:** All show same 5 parts with same data

### Test 8: Reset/Reinitialization
**Expected Behavior:** Clearing storage triggers reseed
1. Open browser DevTools → Application → Local Storage
2. Find and delete `parts_inventory` and `inventory_initialized` keys
3. Refresh app
4. **Verify:** App automatically reseeds with 5 categories (no errors)

## Advanced Testing

### Test 9: Concurrent Operations
**Expected Behavior:** Multiple CRUD operations work without conflict
1. Simultaneously:
   - Reserve part from one screen
   - View admin stats on another
   - Navigate between categories
2. **Verify:** No data corruption, all operations succeed

### Test 10: Network Latency Simulation
**Expected Behavior:** App works smoothly offline
1. Disconnect from internet
2. Perform CRUD operations (reserve, search, filter)
3. **Verify:** All operations work normally (all data is local)

### Test 11: Large Dataset
**Expected Behavior:** App handles many parts efficiently
1. Use local_storage_helper methods to insert 100+ parts:
```dart
for (int i = 0; i < 100; i++) {
  await helper.insertPart({
    'id': 'test-$i',
    'name': 'Test Part $i',
    'category': categories[i % 5],
    'stockCount': Random().nextInt(100),
    'price': 1000.0 + i * 100,
    // ... other fields
  });
}
```
2. **Verify:** App still loads and filters quickly (< 1 second)

### Test 12: Error Scenarios
**Expected Behavior:** Graceful error handling

#### a) Corrupted Storage
1. Manually edit `localStorage['parts_inventory']` to invalid JSON in DevTools
2. Refresh app
3. **Verify:** Error caught, logged, app continues with empty state

#### b) Missing Fields
1. Insert part with missing required fields
```dart
await helper.insertPart({'id': 'incomplete'});
```
2. Retrieve all parts
3. **Verify:** App handles null values gracefully with defaults

#### c) Duplicate IDs
1. Try to insert part with existing ID
2. **Verify:** Either overwrites or validates before insert

## Browser DevTools Verification

### Check Stored Data
```javascript
// In browser console, view all stored parts as JSON:
localStorage.getItem('parts_inventory')

// Output should be:
// [{"id":"engine-001","name":"Performance Engine Oil",...},...]
```

### Monitor Storage Size
```javascript
// Check how much storage is used:
JSON.stringify(localStorage).length  // Should be ~5-10KB for seed data

// Check individual key:
localStorage.getItem('parts_inventory').length
```

### Check Initialization Flag
```javascript
// Verify database was initialized:
localStorage.getItem('inventory_initialized')  // Should be "true"
```

## Performance Benchmarks

| Operation | Expected Time |
|-----------|--------------|
| Initialize database (first run) | < 100ms |
| Load all parts (5 items) | < 50ms |
| Search 5 parts | < 20ms |
| Update part stock | < 30ms |
| Insert new part | < 40ms |
| Get inventory stats | < 50ms |

## Troubleshooting

### Issue: App shows "No parts found"
**Solution:**
1. Check browser console for errors
2. Verify `shared_preferences` is installed: `flutter pub get`
3. Clear storage: `localStorage.clear()` in DevTools
4. Restart app

### Issue: Stock changes not persisting
**Solution:**
1. Verify `updatePart()` is called instead of just updating UI
2. Check browser console for JSON serialization errors
3. Ensure `LocalStorageHelper.instance` is used (not creating new instance)

### Issue: App crashes when loading
**Solution:**
1. Check for null pointer exceptions in console
2. Verify all Map keys exist before accessing
3. Check that JSON is being decoded correctly

### Issue: Images not loading
**Solution:**
1. Check Unsplash URLs are accessible from your network
2. Verify image URLs have `?q=80&w=1200&fit=crop` parameters
3. Check browser console for 403/404 errors

## Automated Test Example

```dart
// Run this as a unit test:
void main() {
  test('Local storage CRUD operations', () async {
    final helper = LocalStorageHelper.instance;
    
    // Initialize
    await helper.initDatabase();
    
    // Verify seed data
    final initial = await helper.getAllParts();
    expect(initial.length, 5);
    
    // Insert new part
    await helper.insertPart({'id': 'test', 'name': 'Test'});
    final afterInsert = await helper.getAllParts();
    expect(afterInsert.length, 6);
    
    // Update part
    bool updated = await helper.updatePart('test', {'name': 'Updated'});
    expect(updated, true);
    
    // Delete part
    bool deleted = await helper.deletePart('test');
    expect(deleted, true);
    final final = await helper.getAllParts();
    expect(final.length, 5);
    
    // Cleanup
    await helper.clearAll();
  });
}
```

## Release Checklist

Before deploying to production:
- [ ] All 5 seed categories display correctly
- [ ] Data persists across app restarts
- [ ] CRUD operations work without errors
- [ ] Admin stats calculate correctly
- [ ] Search and filtering work properly
- [ ] Images load from Unsplash
- [ ] No console errors on startup
- [ ] Performance benchmarks met
- [ ] Works offline
- [ ] Error states handled gracefully

---

**Testing Status:** Ready for comprehensive validation
**Last Updated:** 2026-06-15
