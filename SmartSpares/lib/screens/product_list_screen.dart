import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../widgets/part_card.dart';

class ProductListScreen extends StatelessWidget {
  final String? category;
  const ProductListScreen({super.key, this.category});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<InventoryProvider>(context);
    if (category != null) prov.setCategory(category);
    final list = prov.parts;
    return Scaffold(
      appBar: AppBar(title: Text(category == null ? 'Products' : '$category')), 
      body: list.isEmpty
          ? const Center(child: Text('No parts found'))
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) => PartCard(part: list[i]),
            ),
    );
  }
}
