import 'package:material_ui/material_ui.dart';

class ToolModel {
  final String name;
  final String location;
  final double distanceKm;
  final double pricePerDay;
  final double rating;
  final int reviews;
  final String imageUrl;
  final IconData icon; // shown only if the photo cannot load

  const ToolModel({
    required this.name,
    required this.location,
    required this.distanceKm,
    required this.pricePerDay,
    required this.rating,
    required this.reviews,
    required this.imageUrl,
    required this.icon,
  });
}
