import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/spare_part.dart';
import '../providers/app_state.dart';

class DetailScreen extends StatelessWidget {
  final SparePart part;
  const DetailScreen({super.key, required this.part});

  @override
  Widget build(BuildContext context) {
    final app = Provider.of<AppState>(context);
    final isMechanic = app.currentRole == AppUserRole.mechanic;
    final price = isMechanic ? part.mechanicPrice : part.retailPrice;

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
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (c, e, st) => Container(height: 220, color: Colors.black12, child: const Center(child: Icon(Icons.image_not_supported, size: 48, color: Colors.white54))),
              ),
            ),
            const SizedBox(height: 12),
            Text(part.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text('SKU: ${part.partNumber} • ${part.compatibility.join(', ')}', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: part.availability == Availability.inStock ? Colors.green : (part.availability == Availability.lowStock ? Colors.amber : Colors.red), borderRadius: BorderRadius.circular(20)), child: Text(part.availability == Availability.inStock ? 'In Stock' : (part.availability == Availability.lowStock ? 'Low Stock' : 'Out of Stock'), style: const TextStyle(color: Colors.white))),
            const SizedBox(height: 12),
            Text(part.description),
            const SizedBox(height: 12),
            Text('Price: KES ${price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.amber)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.shopping_cart),
              label: Text(isMechanic ? 'Reserve (Mechanic)' : 'Add to Cart'),
              onPressed: part.availability == Availability.outOfStock ? null : () {
                // Decrement stock locally
                final newQty = (part.quantity - 1).clamp(0, 99999);
                Provider.of<AppState>(context, listen: false).updateQuantity(part.id, newQty as int);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Action completed')));
              },
            ),
          ],
        ),
      ),
    );
  }
}
