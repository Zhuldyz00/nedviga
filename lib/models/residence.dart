class Residence {
  final String id;
  final String name;
  final String location;
  final double price;
  final double rating;
  final String imageUrl;
  final List<String> amenities;
  final String status;

  const Residence({
    required this.id,
    required this.name,
    required this.location,
    required this.price,
    required this.rating,
    required this.imageUrl,
    this.amenities = const [],
    this.status = 'Қолжетімді',
  });
}

