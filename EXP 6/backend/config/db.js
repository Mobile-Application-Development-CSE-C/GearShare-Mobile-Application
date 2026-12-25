const mongoose = require('mongoose');
const Tool = require('../models/Tool');

const DEFAULT_TOOLS = [
  {
    name: 'Cordless Power Drill',
    category: 'Power Tools',
    description:
      '20V brushless cordless power drill with two lithium-ion batteries, fast charger, and 18-piece drill bit set.',
    location: 'Pollachi',
    distanceKm: 1.2,
    pricePerDay: 150,
    rating: 4.8,
    reviews: 126,
    imageUrl:
      'https://images.pexels.com/photos/7285919/pexels-photo-7285919.jpeg?auto=compress&cs=tinysrgb&w=600',
    isAvailable: true,
    ownerName: 'Karthik Rajan',
    latitude: 10.6652,
    longitude: 77.0114,
  },
  {
    name: 'Claw Hammer',
    category: 'Hand Tools',
    description:
      'Forged steel 16 oz claw hammer with ergonomic grip.',
    location: 'Coimbatore',
    distanceKm: 3.5,
    pricePerDay: 80,
    rating: 4.6,
    reviews: 74,
    imageUrl:
      'https://images.pexels.com/photos/8447846/pexels-photo-8447846.jpeg?auto=compress&cs=tinysrgb&w=600',
    isAvailable: true,
    ownerName: 'Meena Sundaram',
    latitude: 11.0168,
    longitude: 76.9558,
  },
  {
    name: 'Lawn Mower',
    category: 'Garden',
    description:
      'Heavy-duty electric rotary lawn mower.',
    location: 'Pollachi',
    distanceKm: 2.1,
    pricePerDay: 300,
    rating: 4.7,
    reviews: 58,
    imageUrl:
      'https://images.pexels.com/photos/4162009/pexels-photo-4162009.jpeg?auto=compress&cs=tinysrgb&w=600',
    isAvailable: true,
    ownerName: 'Senthil Kumar',
    latitude: 10.6531,
    longitude: 76.9922,
  },
  {
    name: 'Paint Roller Set',
    category: 'Painting',
    description:
      'Complete interior and exterior paint roller kit.',
    location: 'Udumalpet',
    distanceKm: 6.0,
    pricePerDay: 90,
    rating: 4.5,
    reviews: 41,
    imageUrl:
      'https://images.pexels.com/photos/5482138/pexels-photo-5482138.jpeg?auto=compress&cs=tinysrgb&w=600',
    isAvailable: true,
    ownerName: 'Arun Prasad',
    latitude: 10.5881,
    longitude: 77.2478,
  },
  {
    name: 'Hand Tool Set',
    category: 'Repair',
    description:
      '65-piece household repair kit.',
    location: 'Pollachi',
    distanceKm: 0.8,
    pricePerDay: 100,
    rating: 4.9,
    reviews: 203,
    imageUrl:
      'https://images.pexels.com/photos/5194769/pexels-photo-5194769.jpeg?auto=compress&cs=tinysrgb&w=600',
    isAvailable: true,
    ownerName: 'Divya Bharathi',
    latitude: 10.6624,
    longitude: 77.0011,
  },
  {
    name: 'Carpentry Kit',
    category: 'Carpentry',
    description:
      'Professional woodworking tool bundle.',
    location: 'Coimbatore',
    distanceKm: 4.2,
    pricePerDay: 120,
    rating: 4.6,
    reviews: 67,
    imageUrl:
      'https://images.pexels.com/photos/6790040/pexels-photo-6790040.jpeg?auto=compress&cs=tinysrgb&w=600',
    isAvailable: true,
    ownerName: 'Vigneshwaran M',
    latitude: 11.0045,
    longitude: 76.9616,
  },
];

const seedDefaultTools = async () => {
  const count = await Tool.countDocuments();

  if (count === 0) {
    await Tool.insertMany(DEFAULT_TOOLS);
    console.log('Default tools added successfully.');
  }
};

const connectDB = async () => {
  const uri = process.env.MONGODB_URI;

  if (!uri) {
    console.error('MongoDB URI missing in .env file.');
    process.exit(1);
  }

  try {
    console.log(
      'MongoDB URI Type:',
      uri.startsWith('mongodb://') ? 'Normal URI' : 'SRV URI'
    );

    const conn = await mongoose.connect(uri, {
      serverSelectionTimeoutMS: 10000,
    });

    console.log('MongoDB Connected Successfully!');
    console.log(`Database Host: ${conn.connection.host}`);

    await seedDefaultTools();

    return true;
  } catch (error) {
    console.error('MongoDB Connection Failed:', error.message);
    process.exit(1);
  }
};

module.exports = {
  connectDB,
  seedDefaultTools,
  DEFAULT_TOOLS,
};