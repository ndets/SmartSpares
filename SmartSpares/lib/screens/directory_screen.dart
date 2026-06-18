import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartspares_hub/services/api_service.dart';
import '../providers/app_state.dart';
import '../providers/cart_provider.dart';
import '../models/spare_part.dart';
import 'detail_screen.dart';
import 'cart_screen.dart';

class DirectoryScreen extends StatefulWidget {
  final String? initialCategory;
  const DirectoryScreen({super.key, this.initialCategory});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  String? _selectedCategory;
  String _query = '';
  late final Future<List<dynamic>> _marketUpdatesFuture;
  String? _marketBannerMessage;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _marketUpdatesFuture = _loadMarketUpdates();
  }

  @override
  Widget build(BuildContext context) {
    final app = Provider.of<AppState>(context);
    final cart = Provider.of<CartProvider>(context);
    final list = app.queryInventory(query: _query, category: _selectedCategory);

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedCategory == null ? 'Directory' : _selectedCategory!),
        actions: [
          IconButton(
            tooltip: 'Shopping cart',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen())),
            icon: Badge(
              isLabelVisible: cart.itemCount > 0,
              label: Text('${cart.itemCount}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search name, SKU or vehicle...',
                filled: true,
                fillColor: const Color(0xFF1E293B),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: ['Engine','Brakes','Suspension','Electrical','Accessories'].map((c) {
                  final sel = c == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: sel,
                      onSelected: (_) => setState(() => _selectedCategory = sel ? null : c),
                      selectedColor: const Color(0xFFF59E0B),
                      backgroundColor: const Color(0xFF1E293B),
                      labelStyle: const TextStyle(color: Colors.white),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            _buildMarketUpdatesSection(),
            const SizedBox(height: 12),
            Expanded(
              child: list.isEmpty ? const Center(child: Text('No parts found')) : ListView.builder(
                itemCount: list.length,
                itemBuilder: (c, i) {
                  final p = list[i] as Map<String, dynamic>;
                  final partItem = _mapToSparePart(p);
                  return Card(
                    color: const Color(0xFF1E293B),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          partItem.imageUrl,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, e, st) => Container(width: 64, height: 64, color: Colors.black12, child: const Icon(Icons.image_not_supported, color: Colors.white54)),
                        ),
                      ),
                      title: Text(partItem.name, style: const TextStyle(color: Colors.white)),
                      subtitle: Text('${partItem.partNumber} • ${partItem.compatibility.join(', ')}', style: const TextStyle(color: Colors.white70)),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(_priceForRole(partItem), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber)),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: _statusColor(partItem), borderRadius: BorderRadius.circular(20)),
                            child: Text(_availabilityText(partItem), style: const TextStyle(color: Colors.white)),
                          )
                        ],
                      ),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(part: partItem))),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildMarketUpdatesSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Live Market Updates',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Streaming external market notices with automatic offline fallback.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 260,
            child: FutureBuilder<List<dynamic>>(
              future: _marketUpdatesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.amber.shade700),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return _buildMarketErrorState(snapshot.error);
                }

                final updates = _parseMarketUpdates(snapshot.data);

                if (updates.isEmpty) {
                  return const Center(
                    child: Text(
                      'No market updates available.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                return Column(
                  children: [
                    if (_marketBannerMessage != null) ...[
                      _buildMarketBanner(_marketBannerMessage!),
                      const SizedBox(height: 12),
                    ],
                    Expanded(
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: updates.length,
                        itemBuilder: (context, index) {
                          final update = updates[index];
                          return Container(
                            width: 280,
                            margin: const EdgeInsets.only(right: 12),
                            child: Card(
                              color: const Color(0xFF1E293B),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.amber.withOpacity(0.14),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        'Market Pulse',
                                        style: TextStyle(
                                          color: Colors.amber,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      update.title,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Expanded(
                                      child: Text(
                                        update.body,
                                        maxLines: 6,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          height: 1.45,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<List<dynamic>> _loadMarketUpdates() async {
    _marketBannerMessage = null;

    try {
      return await ApiService().fetchLiveMarketUpdates();
    } on ApiServiceException catch (error) {
      _marketBannerMessage = error.message;

      if (error.message.contains('Error 500')) {
        return ApiService.fallbackUpdates;
      }

      rethrow;
    } catch (_) {
      _marketBannerMessage =
          'Live market stream is unavailable. Showing cached updates from local storage.';
      return ApiService.fallbackUpdates;
    }
  }

  Widget _buildMarketErrorState(Object? error) {
    final message = _resolveMarketErrorMessage(error);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Colors.amber,
            size: 36,
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketBanner(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.withOpacity(0.28)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            color: Colors.amber,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _resolveMarketErrorMessage(Object? error) {
    if (error is ApiServiceException) {
      return error.message;
    }

    final rawMessage = error?.toString() ?? '';

    if (rawMessage.contains('Unauthorized access')) {
      return 'Unauthorized access. Please check your system API token credentials.';
    }

    if (rawMessage.contains('Error 404')) {
      return 'Resource server endpoint not found (Error 404).';
    }

    if (rawMessage.contains('Error 500')) {
      return 'Remote server error (Error 500). Displaying local database cache.';
    }

    return 'Unable to load market updates right now.';
  }

  List<_MarketUpdate> _parseMarketUpdates(List<dynamic>? payload) {
    if (payload == null) {
      return const <_MarketUpdate>[];
    }

    return payload
        .whereType<Map>()
        .map((entry) => entry.map(
              (key, value) => MapEntry(key.toString(), value),
            ))
        .map(
          (item) => _MarketUpdate(
            title: _readFirstString(
              item,
              const ['title', 'setup', 'name'],
              fallback: 'Market update unavailable',
            ),
            body: _readFirstString(
              item,
              const ['body', 'punchline', 'description'],
              fallback: 'No additional details were returned by the server.',
            ),
          ),
        )
        .toList(growable: false);
  }

  String _readFirstString(
    Map<String, dynamic> item,
    List<String> keys, {
    required String fallback,
  }) {
    for (final key in keys) {
      final value = item[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    return fallback;
  }

  SparePart _mapToSparePart(Map<String, dynamic> item) {
    final quantity = _readInt(item['stockCount']);

    return SparePart(
      id: _readString(item['id'], fallback: 'unknown-part'),
      name: _readString(item['name'], fallback: 'Unnamed Part'),
      partNumber: _readString(item['partNumber'], fallback: 'No SKU'),
      category: _readString(item['category'], fallback: 'Accessories'),
      retailPrice: _readDouble(item['priceRetail'] ?? item['price']),
      mechanicPrice: _readDouble(item['priceMechanic'] ?? item['price']),
      availability: _availabilityFromQuantity(quantity),
      quantity: quantity,
      compatibility: _readCompatibility(item['compatibility']),
      description: _readString(
        item['description'],
        fallback: 'No description available.',
      ),
      imageUrl: _readString(item['imageUrl']),
    );
  }

  Availability _availabilityFromQuantity(int quantity) {
    if (quantity <= 0) {
      return Availability.outOfStock;
    }

    if (quantity < 5) {
      return Availability.lowStock;
    }

    return Availability.inStock;
  }

  List<String> _readCompatibility(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList(growable: false);
    }

    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) {
      return const <String>['Compatibility not specified'];
    }

    return <String>[text];
  }

  double _readDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  int _readInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _readString(dynamic value, {String fallback = ''}) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  String _priceForRole(SparePart p) {
    final app = Provider.of<AppState>(context, listen: false);
    final v = app.currentRole == AppUserRole.mechanic ? p.mechanicPrice : p.retailPrice;
    return 'KES ${v.toStringAsFixed(0)}';
  }

  Color _statusColor(SparePart p) {
    if (p.availability == Availability.outOfStock) return Colors.red;
    if (p.availability == Availability.lowStock) return Colors.amber;
    return Colors.green;
  }

  String _availabilityText(SparePart p) {
    switch (p.availability) {
      case Availability.inStock:
        return 'In Stock';
      case Availability.lowStock:
        return 'Low Stock';
      case Availability.outOfStock:
        return 'Out of Stock';
    }
  }
}

class _MarketUpdate {
  final String title;
  final String body;

  const _MarketUpdate({
    required this.title,
    required this.body,
  });
}
