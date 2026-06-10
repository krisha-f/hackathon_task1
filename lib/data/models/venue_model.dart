class Venue {
  final String id;
  final String name;
  final String location;
  final String imageUrl;
  final double pricePerHour;

  Venue({
    required this.id,
    required this.name,
    required this.location,
    required this.imageUrl,
    required this.pricePerHour,
  });

  factory Venue.fromJson(Map<String, dynamic> json) {
    return Venue(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      location: json['location'] ?? '',
      imageUrl: json['image_url'] ?? 'https://via.placeholder.com/150',
      pricePerHour: (json['price_per_hour'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'location': location,
    'image_url': imageUrl,
    'price_per_hour': pricePerHour,
  };
}