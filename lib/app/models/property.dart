class Property {
  final String id;
  final String name;
  final String description;
  final String location;
  final double price;
  final double surfaceArea;
  final int numberOfRooms;
  final bool isAvailable;
  final String ownerId;
  final String imageUrl; // Ajout de l'URL de l'image

  Property({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.price,
    required this.surfaceArea,
    required this.numberOfRooms,
    required this.isAvailable,
    required this.ownerId,
    this.imageUrl = '', // Image par défaut vide
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      location: json['location'],
      price: (json['price'] as num).toDouble(),
      surfaceArea: (json['surface_area'] as num).toDouble(),
      numberOfRooms: json['number_of_rooms'],
      isAvailable: json['is_available'],
      ownerId: json['owner_id'],
      imageUrl: json['image_url'] ?? '', // Ajout de l'URL de l'image
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'location': location,
      'price': price,
      'surface_area': surfaceArea,
      'number_of_rooms': numberOfRooms,
      'is_available': isAvailable,
      'owner_id': ownerId,
      'image_url': imageUrl, // Ajout de l'URL de l'image
    };
  }
}