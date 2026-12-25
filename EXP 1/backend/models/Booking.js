const mongoose = require('mongoose');

const bookingSchema = new mongoose.Schema(
  {
    userId: {
      type: String,
      required: [true, 'User ID is required'],
    },
    userName: {
      type: String,
      required: [true, 'User name is required'],
    },
    toolId: {
      type: String,
      required: [true, 'Tool ID is required'],
    },
    toolName: {
      type: String,
      required: [true, 'Tool name is required'],
    },
    toolImageUrl: {
      type: String,
      default: '',
    },
    toolLocation: {
      type: String,
      default: 'Pollachi',
    },
    pricePerDay: {
      type: Number,
      required: true,
    },
    rentalDate: {
      type: Date,
      required: [true, 'Rental date is required'],
    },
    returnDate: {
      type: Date,
      required: [true, 'Return date is required'],
    },
    totalDays: {
      type: Number,
      required: true,
      min: 1,
    },
    totalPrice: {
      type: Number,
      required: true,
      min: 1,
    },
    bookingStatus: {
      type: String,
      enum: ['Confirmed', 'Active', 'Completed', 'Cancelled'],
      default: 'Confirmed',
    },
    returnStatus: {
      type: String,
      enum: ['Pending Return', 'Due Today', 'Returned'],
      default: 'Pending Return',
    },
    notes: {
      type: String,
      default: '',
    },
  },
  {
    collection: 'bookings',
    timestamps: true,
  }
);

module.exports = mongoose.model('Booking', bookingSchema);
