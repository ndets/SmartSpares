import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/part.dart';
import '../providers/inventory_provider.dart';

class ProductDetailScreen extends StatelessWidget {
  final Part part;
  const ProductDetailScreen({super.key, required this.part});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<InventoryProvider>(context);
    final availability = prov.availabilityLabel(part);
    final isMechanic = prov.role == UserRole.mechanic;
    return Scaffold(
      appBar: AppBar(title: Text(part.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                part.imageUrl,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (c, e, st) => Container(
                  height: 200,
                  color: Colors.black12,
                  child: const Center(child: Icon(Icons.image_not_supported, size: 48, color: Colors.white54)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(part.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text('Part #: ${part.partNumber}'),
            const SizedBox(height: 6),
            Row(children: [
              Chip(label: Text(part.category)),
              const SizedBox(width: 8),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: part.stockCount <= 0 ? Colors.red : (part.stockCount < 5 ? Colors.amber : Colors.green), borderRadius: BorderRadius.circular(20)), child: Text(availability, style: const TextStyle(color: Colors.white))),
            ]),
            const SizedBox(height: 12),
            Text(part.description),
            const SizedBox(height: 12),
            Text('Compatibility', style: Theme.of(context).textTheme.titleMedium),
            Wrap(spacing: 8, children: part.compatibility.map((c) => Chip(label: Text(c))).toList()),
            const SizedBox(height: 12),
Text('Pricing', style: Theme.of(context).textTheme.titleMedium),            const SizedBox(height: 6),
            Row(children: [
              Text('KES ${part.priceRetail.toStringAsFixed(0)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              if (isMechanic) Text('Pro: KES ${part.priceMechanic.toStringAsFixed(0)}', style: const TextStyle(fontSize: 18, color: Colors.amber)),
            ]),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.shopping_cart),
              label: Text(isMechanic ? 'Reserve for Repair' : 'Add to Cart / Purchase'),
              onPressed: part.stockCount <= 0 ? null : () async {
                await prov.reservePart(part.id);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reserved successfully!')));
              },
            ),
          ],
        ),
      ),
    );
  }
}
