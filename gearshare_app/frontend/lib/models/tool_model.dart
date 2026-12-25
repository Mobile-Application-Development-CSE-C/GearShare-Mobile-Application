import 'package:material_ui/material_ui.dart';

class ToolModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final String location;
  final double distanceKm;
  final double pricePerDay;
  final double rating;
  final int reviews;
  final String imageUrl;
  final IconData icon; // shown only if the photo cannot load
  final bool isAvailable;
  final String ownerName;
  final String ownerId;
  final double? latitude;
  final double? longitude;

  const ToolModel({
    this.id = '',
    required this.name,
    this.category = 'Power Tools',
    this.description =
        'Well-maintained, verified tool ready for daily rental from a trusted neighbour.',
    required this.location,
    required this.distanceKm,
    required this.pricePerDay,
    required this.rating,
    required this.reviews,
    required this.imageUrl,
    this.icon = Icons.handyman_outlined,
    this.isAvailable = true,
    this.ownerName = 'Verified Owner',
    this.ownerId = '',
    this.latitude,
    this.longitude,
  });

  factory ToolModel.fromJson(Map<String, dynamic> json) {
    final category = (json['category'] ?? 'Power Tools').toString();
    final location = (json['location'] ?? 'Pollachi').toString();
    final defaultCoords = defaultCoordinatesForLocation(location);
    return ToolModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: category,
      description: (json['description'] ??
              'Well-maintained, verified tool ready for daily rental.')
          .toString(),
      location: location,
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 1.5,
      pricePerDay: (json['pricePerDay'] as num?)?.toDouble() ?? 100.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.7,
      reviews: (json['reviews'] as num?)?.toInt() ?? 25,
      imageUrl: (json['imageUrl'] ?? '').toString(),
      icon: _iconForCategory(category),
      isAvailable: json['isAvailable'] as bool? ?? true,
      ownerName: (json['ownerName'] ?? 'Verified Owner').toString(),
      ownerId: (json['ownerId'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? defaultCoords[0],
      longitude: (json['longitude'] as num?)?.toDouble() ?? defaultCoords[1],
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) '_id': id,
        'name': name,
        'category': category,
        'description': description,
        'location': location,
        'distanceKm': distanceKm,
        'pricePerDay': pricePerDay,
        'rating': rating,
        'reviews': reviews,
        'imageUrl': imageUrl,
        'isAvailable': isAvailable,
        'ownerName': ownerName,
        'ownerId': ownerId,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };

  ToolModel copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    String? location,
    double? distanceKm,
    double? pricePerDay,
    double? rating,
    int? reviews,
    String? imageUrl,
    IconData? icon,
    bool? isAvailable,
    String? ownerName,
    String? ownerId,
    double? latitude,
    double? longitude,
  }) {
    return ToolModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      location: location ?? this.location,
      distanceKm: distanceKm ?? this.distanceKm,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      rating: rating ?? this.rating,
      reviews: reviews ?? this.reviews,
      imageUrl: imageUrl ?? this.imageUrl,
      icon: icon ?? this.icon,
      isAvailable: isAvailable ?? this.isAvailable,
      ownerName: ownerName ?? this.ownerName,
      ownerId: ownerId ?? this.ownerId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  static List<double> defaultCoordinatesForLocation(String location) {
    final lower = location.toLowerCase();
    if (lower.contains('coimbatore')) return [11.0168, 76.9558];
    if (lower.contains('udumalpet')) return [10.5881, 77.2478];
    if (lower.contains('kinathukadavu')) return [10.8226, 77.0156];
    // Default Pollachi area coordinates
    return [10.6609, 77.0048];
  }

  static IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'power tools':
        return Icons.bolt;
      case 'hand tools':
        return Icons.build;
      case 'garden':
        return Icons.grass;
      case 'painting':
        return Icons.format_paint;
      case 'carpentry':
        return Icons.carpenter;
      default:
        return Icons.handyman_outlined;
    }
  }
}
