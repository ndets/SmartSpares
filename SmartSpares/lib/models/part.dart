class Part {
  final String id;
  final String name;
  final String partNumber;
  final String category;
  final List<String> compatibility;
  final double priceRetail;
  final double priceMechanic;
  int stockCount;
  final String description;
  final String imageUrl;

  Part({
    required this.id,
    required this.name,
    required this.partNumber,
    required this.category,
    required this.compatibility,
    required this.priceRetail,
    required this.priceMechanic,
    required this.stockCount,
    required this.description,
    required this.imageUrl,
  });
}
