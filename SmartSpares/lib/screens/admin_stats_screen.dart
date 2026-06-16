import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/local_storage_helper.dart';
import '../providers/app_state.dart';
import '../providers/inventory_provider.dart';
import 'auth_screen.dart';

class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({super.key});

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  late Future<void> _dataLoader;
  List<Map<String, dynamic>> _parts = [];
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _dataLoader = _loadData();
  }

  Future<void> _loadData() async {
    final parts = await LocalStorageHelper.instance.getAllParts();
    final stats = await LocalStorageHelper.instance.getInventoryStats();
    
    setState(() {
      _parts = parts;
      _stats = stats;
    });
  }

  String _fmtKES(double v) => NumberFormat.currency(name: 'KES', symbol: 'KES ', decimalDigits: 0).format(v);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('isLoggedIn');
              await prefs.remove('userEmail');
              await prefs.remove('userRole');
              Provider.of<AppState>(context, listen: false).setRole(AppUserRole.customer);
              Provider.of<InventoryProvider>(context, listen: false).toggleRole(UserRole.customer);
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
            },
            icon: const Icon(Icons.exit_to_app),
          )
        ],
      ),
      body: FutureBuilder<void>(
        future: _dataLoader,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error loading data: ${snapshot.error}'));
          }

          // Calculate statistics from loaded parts
          double totalStockValue = 0;
          int inStock = 0;
          int lowStock = 0;
          int outStock = 0;

          for (var part in _parts) {
            final price = (part['price'] ?? part['priceRetail'] ?? 0) as num;
            final stock = (part['stockCount'] ?? 0) as int;
            totalStockValue += price * stock;

            if (stock > 4) {
              inStock++;
            } else if (stock > 0) {
              lowStock++;
            } else {
              outStock++;
            }
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Overview', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: MediaQuery.of(context).size.width > 800 ? 3 : 1,
                  shrinkWrap: true,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 3,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(children: [
                          const Icon(Icons.inventory_2, size: 36, color: Colors.blueGrey),
                          const SizedBox(width: 12),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text('Stock Value', style: Theme.of(context).textTheme.titleMedium), Text(_fmtKES(totalStockValue), style: const TextStyle(fontWeight: FontWeight.bold))])
                        ]),
                      ),
                    ),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(children: [
                          const Icon(Icons.storage, size: 36, color: Colors.orange),
                          const SizedBox(width: 12),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text('Stock Status', style: Theme.of(context).textTheme.titleMedium), Text('In: $inStock  Low: $lowStock  Out: $outStock', style: const TextStyle(fontWeight: FontWeight.bold))])
                        ]),
                      ),
                    ),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(children: [
                          const Icon(Icons.category, size: 36, color: Colors.purple),
                          const SizedBox(width: 12),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text('Total Parts', style: Theme.of(context).textTheme.titleMedium), Text('${_parts.length} items', style: const TextStyle(fontWeight: FontWeight.bold))])
                        ]),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text('Inventory Items', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Expanded(
                  child: _parts.isEmpty
                      ? const Center(child: Text('No inventory items found'))
                      : ListView.builder(
                          itemCount: _parts.length,
                          itemBuilder: (c, i) {
                            final p = _parts[i];
                            final imageUrl = p['imageUrl'] ?? '';
                            final price = (p['price'] ?? p['priceRetail'] ?? 0) as num;
                            final stock = (p['stockCount'] ?? 0) as int;
                            
                            return Card(
                              child: ListTile(
                                leading: imageUrl.isNotEmpty
                                    ? Image.network(imageUrl, width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (c, e, st) => const Icon(Icons.image_not_supported))
                                    : const Icon(Icons.image_not_supported),
                                title: Text(p['name'] ?? 'Unknown'),
                                subtitle: Text('${p['category'] ?? 'N/A'} • Qty: $stock'),
                                trailing: Text(_fmtKES(price.toDouble()), style: const TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            );
                          },
                        ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}

