import 'package:material_ui/material_ui.dart';
import '../models/tool_model.dart';

/// Builds a real photo URL from Pexels (free to use).
String px(int id, {int w = 600}) =>
    'https://images.pexels.com/photos/$id/pexels-photo-$id.jpeg?auto=compress&cs=tinysrgb&w=$w';

final String heroImage = px(4888382, w: 1000);

final List<ToolModel> sampleTools = [
  ToolModel(
    name: 'Cordless Power Drill',
    location: 'Pollachi',
    distanceKm: 1.2,
    pricePerDay: 150,
    rating: 4.8,
    reviews: 126,
    imageUrl: px(7285919),
    icon: Icons.bolt,
  ),
  ToolModel(
    name: 'Claw Hammer',
    location: 'Coimbatore',
    distanceKm: 3.5,
    pricePerDay: 80,
    rating: 4.6,
    reviews: 74,
    imageUrl: px(8447846),
    icon: Icons.hardware,
  ),
  ToolModel(
    name: 'Lawn Mower',
    location: 'Pollachi',
    distanceKm: 2.1,
    pricePerDay: 300,
    rating: 4.7,
    reviews: 58,
    imageUrl: px(4162009),
    icon: Icons.grass,
  ),
  ToolModel(
    name: 'Paint Roller Set',
    location: 'Udumalpet',
    distanceKm: 6.0,
    pricePerDay: 90,
    rating: 4.5,
    reviews: 41,
    imageUrl: px(5482138),
    icon: Icons.format_paint,
  ),
  ToolModel(
    name: 'Hand Tool Set',
    location: 'Pollachi',
    distanceKm: 0.8,
    pricePerDay: 100,
    rating: 4.9,
    reviews: 203,
    imageUrl: px(5194769),
    icon: Icons.build,
  ),
  ToolModel(
    name: 'Carpentry Kit',
    location: 'Coimbatore',
    distanceKm: 4.2,
    pricePerDay: 120,
    rating: 4.6,
    reviews: 67,
    imageUrl: px(6790040),
    icon: Icons.carpenter,
  ),
];

class ToolCategory {
  final String name;
  final String imageUrl;
  final IconData icon;
  ToolCategory(this.name, this.imageUrl, this.icon);
}

final List<ToolCategory> sampleCategories = [
  ToolCategory('Power Tools', px(1249611, w: 300), Icons.bolt),
  ToolCategory('Hand Tools', px(5357150, w: 300), Icons.build),
  ToolCategory('Garden', px(4162016, w: 300), Icons.grass),
  ToolCategory('Painting', px(5583126, w: 300), Icons.format_paint),
  ToolCategory('Carpentry', px(6790040, w: 300), Icons.carpenter),
  ToolCategory('Repair', px(5194769, w: 300), Icons.handyman),
];
