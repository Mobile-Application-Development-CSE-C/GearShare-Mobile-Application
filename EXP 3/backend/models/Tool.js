const mongoose = require('mongoose');

const toolSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, 'Tool name is required'],
      trim: true,
    },
    category: {
      type: String,
      required: [true, 'Category is required'],
      trim: true,
    },
    description: {
      type: String,
      required: [true, 'Description is required'],
      trim: true,
    },
    location: {
      type: String,
      default: 'Pollachi',
      trim: true,
    },
    distanceKm: {
      type: Number,
      default: 1.5,
    },
    pricePerDay: {
      type: Number,
      required: [true, 'Price per day is required'],
      min: 1,
    },
    rating: {
      type: Number,
      default: 4.7,
    },
    reviews: {
      type: Number,
      default: 0,
    },
    imageUrl: {
      type: String,
      required: [true, 'Image URL is required'],
    },
    isAvailable: {
      type: Boolean,
      default: true,
    },
    ownerName: {
      type: String,
      default: 'Verified Owner',
    },
    ownerId: {
      type: String,
      default: '',
    },
    latitude: {
      type: Number,
      default: 10.6609,
    },
    longitude: {
      type: Number,
      default: 77.0048,
    },
  },
  {
    collection: 'tools',
    timestamps: true,
  }
);

module.exports = mongoose.model('Tool', toolSchema);
