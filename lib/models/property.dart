class Property {
  final String id;
  final String name;
  final String location;
  final String description;
  final String imageUrl;
  final double price;
  final double rating;
  final List<String> amenities;
  final double latitude;
  final double longitude;
  final String? details;
  final String? availableFrom;
  final String? propertyType;

  const Property({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.rating,
    required this.latitude,
    required this.longitude,
    this.amenities = const [],
    this.details,
    this.availableFrom,
    this.propertyType,
  });
}

