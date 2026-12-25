const mongoose = require('mongoose');

const notificationSchema = new mongoose.Schema(
  {
    userId: {
      type: String,
      required: [true, 'User ID is required'],
    },
    title: {
      type: String,
      required: [true, 'Title is required'],
      trim: true,
    },
    message: {
      type: String,
      required: [true, 'Message is required'],
      trim: true,
    },
    type: {
      type: String,
      enum: [
        'booking_confirmation',
        'rental_reminder',
        'return_reminder',
        'tool_availability',
        'booking_success',
        'message',
        'system',
      ],
      default: 'booking_confirmation',
    },
    source: {
      type: String,
      enum: ['local', 'fcm', 'backend'],
      default: 'backend',
    },
    isRead: {
      type: Boolean,
      default: false,
    },
    relatedBookingId: {
      type: String,
      default: '',
    },
    relatedToolId: {
      type: String,
      default: '',
    },
  },
  {
    collection: 'notifications',
    timestamps: true,
  }
);

module.exports = mongoose.model('Notification', notificationSchema);
