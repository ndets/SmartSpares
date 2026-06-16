import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/part.dart';
import '../screens/product_detail_screen.dart';

class PartCard extends StatelessWidget {
  final Part part;
  const PartCard({super.key, required this.part});

  Color _statusColor(int count) {
    if (count <= 0) return Colors.redAccent;
    if (count < 5) return Colors.orangeAccent;
    return Colors.greenAccent;
  }

  String _formatKES(double v) {
    final f = NumberFormat.currency(name: 'KES', symbol: 'KES ', decimalDigits: 0);
    return f.format(v);
  }

  @override
  Widget build(BuildContext context) {
    final status = part.stockCount <= 0 ? 'Out of Stock' : (part.stockCount < 5 ? 'Low Stock' : 'In Stock');
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            part.imageUrl,
            width: 64,
            height: 64,
            fit: BoxFit.cover,
            errorBuilder: (c, e, st) => Container(
              width: 64,
              height: 64,
              color: Colors.black12,
              child: const Icon(Icons.image_not_supported, color: Colors.white54),
            ),
          ),
        ),
        title: Text(part.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Part #: ${part.partNumber} • ${part.compatibility.join(', ')}'),
            const SizedBox(height: 6),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: _statusColor(part.stockCount), borderRadius: BorderRadius.circular(20)),
                child: Text(status, style: const TextStyle(color: Colors.white)),
              ),
              const SizedBox(width: 12),
              Text(_formatKES(part.priceRetail), style: const TextStyle(fontWeight: FontWeight.bold)),
            ])
          ],
        ),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailScreen(part: part))),
      ),
    );
  }
}
