import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../widgets/part_card.dart';
import 'product_list_screen.dart';
import 'admin_stats_screen.dart';

const categories = ['Engine', 'Brakes', 'Suspension', 'Electrical', 'Accessories'];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<InventoryProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartSpares Hub'),
        actions: [
          if (prov.role == UserRole.mechanic)
            IconButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminStatsScreen())), icon: const Icon(Icons.bar_chart)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Center(child: Text(prov.role == UserRole.mechanic ? 'Mechanic' : 'Customer')),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search parts, part number, compatibility...',
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              onChanged: (v) => prov.setQuery(v),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length + 1,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  if (idx == 0) {
                    return ChoiceChip(
                      label: const Text('All'),
                      selected: _selectedCategory == null,
                      onSelected: (_) {
                        setState(() => _selectedCategory = null);
                        prov.setCategory(null);
                      },
                    );
                  }
                  final c = categories[idx - 1];
                  return ChoiceChip(
                    label: Text(c),
                    selected: _selectedCategory == c,
                    onSelected: (_) {
                      setState(() => _selectedCategory = c);
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductListScreen(category: c)));
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Text('Featured', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Expanded(
              child: prov.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : prov.parts.isEmpty
                      ? const Center(child: Text('No parts found'))
                      : ListView.builder(
                          itemCount: prov.parts.length,
                          itemBuilder: (context, i) => PartCard(part: prov.parts[i]),
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.search),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProductListScreen())),
      ),
    );
  }
}
