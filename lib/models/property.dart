// lib/models/property.dart
import 'user.dart';
class Property {
  final int id;
  final String title;
  final String description;
  final double price;
  final String propertyType;
  final String transactionType;
  final double surface;
  final int rooms;
  final int bathrooms;
  final String address;
  final String city;
  final double? latitude;
  final double? longitude;
  final List<String> images;
  final int userId;
  final bool isAvailable;
  final DateTime createdAt;
  final User owner;
  // Dans lib/models/property.dart, ajoutez cette méthode à la classe Property
Map<String, dynamic> toJson() {
  return {
    'title': title,
    'description': description,
    'price': price,
    'property_type': propertyType,
    'transaction_type': transactionType,
    'surface': surface,
    'rooms': rooms,
    'bathrooms': bathrooms,
    'address': address,
    'city': city,
    'latitude': latitude,
    'longitude': longitude,
    'images': images,
  };
}

  Property({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.propertyType,
    required this.transactionType,
    required this.surface,
    required this.rooms,
    required this.bathrooms,
    required this.address,
    required this.city,
    this.latitude,
    this.longitude,
    required this.images,
    required this.userId,
    required this.isAvailable,
    required this.createdAt,
    required this.owner,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      propertyType: json['property_type'],
      transactionType: json['transaction_type'],
      surface: (json['surface'] as num).toDouble(),
      rooms: json['rooms'],
      bathrooms: json['bathrooms'],
      address: json['address'],
      city: json['city'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      images: List<String>.from(json['images'] ?? []),
      userId: json['user_id'],
      isAvailable: json['is_available'],
      createdAt: DateTime.parse(json['created_at']),
      owner: User.fromJson(json['owner']),
    );
  }

  String get formattedPrice {
    if (price >= 1000000) {
      return '${(price / 1000000).toStringAsFixed(1)}M TND';
    } else if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(0)}K TND';
    }
    return '${price.toInt()} TND';
  }

  String get typeDisplay {
    return '$propertyType • $transactionType';
  }

  String get details {
    return '${surface.toInt()} m² • $rooms pièces • $bathrooms sdb';
  }
}