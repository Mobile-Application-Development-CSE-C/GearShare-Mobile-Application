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
  });

  factory ToolModel.fromJson(Map<String, dynamic> json) {
    final category = (json['category'] ?? 'Power Tools').toString();
    return ToolModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: category,
      description: (json['description'] ??
              'Well-maintained, verified tool ready for daily rental.')
          .toString(),
      location: (json['location'] ?? 'Pollachi').toString(),
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 1.5,
      pricePerDay: (json['pricePerDay'] as num?)?.toDouble() ?? 100.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.7,
      reviews: (json['reviews'] as num?)?.toInt() ?? 25,
      imageUrl: (json['imageUrl'] ?? '').toString(),
      icon: _iconForCategory(category),
      isAvailable: json['isAvailable'] as bool? ?? true,
      ownerName: (json['ownerName'] ?? 'Verified Owner').toString(),
      ownerId: (json['ownerId'] ?? '').toString(),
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
    );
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
