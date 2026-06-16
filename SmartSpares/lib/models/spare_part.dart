enum Availability { inStock, lowStock, outOfStock }

class SparePart {
  final String id;
  final String name;
  final String partNumber;
  final String category;
  final double retailPrice;
  final double mechanicPrice;
  Availability availability;
  int quantity;
  final List<String> compatibility;
  final String description;
  final String imageUrl;

  SparePart({
    required this.id,
    required this.name,
    required this.partNumber,
    required this.category,
    required this.retailPrice,
    required this.mechanicPrice,
    required this.availability,
    required this.quantity,
    required this.compatibility,
    required this.description,
    required this.imageUrl,
  });
}
