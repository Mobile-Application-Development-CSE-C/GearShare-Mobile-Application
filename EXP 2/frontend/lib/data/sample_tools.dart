import 'package:material_ui/material_ui.dart';
import '../models/tool_model.dart';

/// Builds a real photo URL from Pexels (free to use).
String px(int id, {int w = 600}) =>
    'https://images.pexels.com/photos/$id/pexels-photo-$id.jpeg?auto=compress&cs=tinysrgb&w=$w';

final String heroImage = px(4888382, w: 1000);

final List<ToolModel> sampleTools = [
  ToolModel(
    id: 'sample_1',
    name: 'Cordless Power Drill',
    category: 'Power Tools',
    description:
        '20V brushless cordless power drill with two lithium-ion batteries, fast charger, and 18-piece drill bit set. Ideal for wood, metal, and masonry.',
    location: 'Pollachi',
    distanceKm: 1.2,
    pricePerDay: 150,
    rating: 4.8,
    reviews: 126,
    imageUrl: px(7285919),
    icon: Icons.bolt,
    isAvailable: true,
    ownerName: 'Karthik Rajan',
    latitude: 10.6652,
    longitude: 77.0114,
  ),
  ToolModel(
    id: 'sample_2',
    name: 'Claw Hammer',
    category: 'Hand Tools',
    description:
        'Forged steel 16 oz claw hammer with ergonomic anti-vibration fiberglass grip for carpentry and home framing projects.',
    location: 'Coimbatore',
    distanceKm: 3.5,
    pricePerDay: 80,
    rating: 4.6,
    reviews: 74,
    imageUrl: px(8447846),
    icon: Icons.hardware,
    isAvailable: true,
    ownerName: 'Meena Sundaram',
    latitude: 11.0168,
    longitude: 76.9558,
  ),
  ToolModel(
    id: 'sample_3',
    name: 'Lawn Mower',
    category: 'Garden',
    description:
        'Heavy-duty 1400W electric rotary lawn mower with 5-level cutting height adjustment and 35L grass collection bag.',
    location: 'Pollachi',
    distanceKm: 2.1,
    pricePerDay: 300,
    rating: 4.7,
    reviews: 58,
    imageUrl: px(4162009),
    icon: Icons.grass,
    isAvailable: true,
    ownerName: 'Senthil Kumar',
    latitude: 10.6531,
    longitude: 76.9922,
  ),
  ToolModel(
    id: 'sample_4',
    name: 'Paint Roller Set',
    category: 'Painting',
    description:
        'Complete 9-inch interior & exterior paint roller kit with extension pole, angled brush, paint tray, and microfiber sleeves.',
    location: 'Udumalpet',
    distanceKm: 6.0,
    pricePerDay: 90,
    rating: 4.5,
    reviews: 41,
    imageUrl: px(5482138),
    icon: Icons.format_paint,
    isAvailable: true,
    ownerName: 'Arun Prasad',
    latitude: 10.5881,
    longitude: 77.2478,
  ),
  ToolModel(
    id: 'sample_5',
    name: 'Hand Tool Set',
    category: 'Repair',
    description:
        '65-piece mechanic and household repair kit including ratchet wrenches, precision screwdrivers, pliers, and measuring tape in a carry case.',
    location: 'Pollachi',
    distanceKm: 0.8,
    pricePerDay: 100,
    rating: 4.9,
    reviews: 203,
    imageUrl: px(5194769),
    icon: Icons.build,
    isAvailable: true,
    ownerName: 'Divya Bharathi',
    latitude: 10.6624,
    longitude: 77.0011,
  ),
  ToolModel(
    id: 'sample_6',
    name: 'Carpentry Kit',
    category: 'Carpentry',
    description:
        'Professional woodworking bundle with hand saw, wood chisels, try square, block plane, and bar clamps for furniture & framing work.',
    location: 'Coimbatore',
    distanceKm: 4.2,
    pricePerDay: 120,
    rating: 4.6,
    reviews: 67,
    imageUrl: px(6790040),
    icon: Icons.carpenter,
    isAvailable: true,
    ownerName: 'Vigneshwaran M',
    latitude: 11.0045,
    longitude: 76.9616,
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
