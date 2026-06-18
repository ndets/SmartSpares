import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/part.dart';
import '../providers/inventory_provider.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Part part;
  const ProductDetailScreen({super.key, required this.part});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<InventoryProvider>(context);
    final cart = Provider.of<CartProvider>(context);
    final availability = prov.availabilityLabel(part);
    final isMechanic = prov.role == UserRole.mechanic;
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
            Text('Pricing', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Row(children: [
              Text('KES ${part.priceRetail.toStringAsFixed(0)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              if (isMechanic) Text('Pro: KES ${part.priceMechanic.toStringAsFixed(0)}', style: const TextStyle(fontSize: 18, color: Colors.amber)),
            ]),
            if (inCart) ...[
              const SizedBox(height: 8),
              Text('$cartQty in cart', style: const TextStyle(color: Colors.white70)),
            ],
            const SizedBox(height: 20),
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
                onPressed: part.stockCount <= 0
                    ? null
                    : () async {
                        final error = await cart.addPart(part, isMechanic: isMechanic);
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
