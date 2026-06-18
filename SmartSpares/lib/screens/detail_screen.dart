import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/spare_part.dart';
import '../providers/app_state.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';

class DetailScreen extends StatelessWidget {
  final SparePart part;
  const DetailScreen({super.key, required this.part});

  @override
  Widget build(BuildContext context) {
    final app = Provider.of<AppState>(context);
    final cart = Provider.of<CartProvider>(context);
    final isMechanic = app.currentRole == AppUserRole.mechanic;
    final price = isMechanic ? part.mechanicPrice : part.retailPrice;
    final inCart = cart.items.any((i) => i.partId == part.id);
    final cartQty = inCart ? cart.items.firstWhere((i) => i.partId == part.id).quantity : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(part.name),
        actions: [
          IconButton(
            tooltip: 'View cart',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen())),
            icon: Badge(
              isLabelVisible: cart.itemCount > 0,
              label: Text('${cart.itemCount}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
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
            if (inCart) ...[
              const SizedBox(height: 8),
              Text('$cartQty in cart', style: const TextStyle(color: Colors.white70)),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(isMechanic ? 'Add to Cart (Mechanic Price)' : 'Add to Cart'),
                onPressed: part.availability == Availability.outOfStock
                    ? null
                    : () async {
                        final error = await cart.addSparePart(part, isMechanic: isMechanic);
                        if (!context.mounted) return;

                        if (error != null) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
                          return;
                        }

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${part.name} added to cart'),
                            action: SnackBarAction(
                              label: 'View Cart',
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const CartScreen()),
                              ),
                            ),
                          ),
                        );
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
