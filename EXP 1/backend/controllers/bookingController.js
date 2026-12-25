const Booking = require('../models/Booking');
const Tool = require('../models/Tool');
const Notification = require('../models/Notification');

// POST /api/bookings
const createBooking = async (req, res) => {
  try {
    const {
      userId,
      userName,
      toolId,
      toolName,
      toolImageUrl,
      toolLocation,
      pricePerDay,
      rentalDate,
      returnDate,
      notes,
    } = req.body;

    if (!userId || !toolId || !rentalDate || !returnDate) {
      return res.status(400).json({
        success: false,
        message: 'userId, toolId, rentalDate, and returnDate are required.',
      });
    }

    const start = new Date(rentalDate);
    const end = new Date(returnDate);
    if (Number.isNaN(start.getTime()) || Number.isNaN(end.getTime())) {
      return res.status(400).json({
        success: false,
        message: 'Invalid rental or return date.',
      });
    }

    if (end < start) {
      return res.status(400).json({
        success: false,
        message: 'Return date must be on or after the rental date.',
      });
    }

    const msPerDay = 1000 * 60 * 60 * 24;
    const diffDays = Math.round(
      (new Date(end.getFullYear(), end.getMonth(), end.getDate()) -
        new Date(start.getFullYear(), start.getMonth(), start.getDate())) /
        msPerDay
    );
    const totalDays = diffDays < 1 ? 1 : diffDays;

    let resolvedPricePerDay = Number(pricePerDay) || 0;
    let resolvedToolName = toolName || '';
    let resolvedImage = toolImageUrl || '';
    let resolvedLocation = toolLocation || 'Pollachi';

    if (toolId.match(/^[0-9a-fA-F]{24}$/)) {
      const tool = await Tool.findById(toolId);
      if (tool) {
        if (!tool.isAvailable) {
          return res.status(409).json({
            success: false,
            message: `${tool.name} is currently unavailable for booking.`,
          });
        }
        resolvedPricePerDay = tool.pricePerDay;
        resolvedToolName = tool.name;
        resolvedImage = tool.imageUrl;
        resolvedLocation = tool.location;
        tool.isAvailable = false;
        await tool.save();
      }
    }

    const totalPrice = totalDays * resolvedPricePerDay;

    const booking = await Booking.create({
      userId,
      userName: userName || 'GearShare User',
      toolId,
      toolName: resolvedToolName,
      toolImageUrl: resolvedImage,
      toolLocation: resolvedLocation,
      pricePerDay: resolvedPricePerDay,
      rentalDate: start,
      returnDate: end,
      totalDays,
      totalPrice,
      bookingStatus: 'Confirmed',
      returnStatus: 'Pending Return',
      notes: notes || '',
    });

    // Store booking confirmation and reminder notifications in MongoDB.
    await Notification.insertMany([
      {
        userId,
        title: 'Booking Confirmed',
        message: `Your booking for ${resolvedToolName} (${totalDays} day${totalDays > 1 ? 's' : ''}, Rs.${totalPrice}) is confirmed.`,
        type: 'booking_confirmation',
        relatedBookingId: booking._id.toString(),
        relatedToolId: toolId,
      },
      {
        userId,
        title: 'Return Date Reminder',
        message: `Remember to return ${resolvedToolName} on ${end.toDateString()}.`,
        type: 'return_reminder',
        relatedBookingId: booking._id.toString(),
        relatedToolId: toolId,
      },
    ]);

    return res.status(201).json({
      success: true,
      message: 'Booking confirmed successfully.',
      data: booking,
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to create booking.',
    });
  }
};

// GET /api/bookings?userId=...
const getBookings = async (req, res) => {
  try {
    const filter = {};
    if (req.query.userId) {
      filter.userId = req.query.userId;
    }
    const bookings = await Booking.find(filter).sort({ createdAt: -1 });
    return res.status(200).json({ success: true, data: bookings });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

// GET /api/bookings/user/:userId
const getUserBookings = async (req, res) => {
  try {
    const bookings = await Booking.find({ userId: req.params.userId }).sort({
      createdAt: -1,
    });
    return res.status(200).json({ success: true, data: bookings });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

// GET /api/bookings/:id
const getBookingById = async (req, res) => {
  try {
    const booking = await Booking.findById(req.params.id);
    if (!booking) {
      return res
        .status(404)
        .json({ success: false, message: 'Booking not found.' });
    }
    return res.status(200).json({ success: true, data: booking });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

// PUT /api/bookings/:id
const updateBooking = async (req, res) => {
  try {
    const booking = await Booking.findById(req.params.id);
    if (!booking) {
      return res
        .status(404)
        .json({ success: false, message: 'Booking not found.' });
    }

    const { bookingStatus, returnStatus } = req.body;
    if (bookingStatus) booking.bookingStatus = bookingStatus;
    if (returnStatus) booking.returnStatus = returnStatus;
    await booking.save();

    // If tool is returned or booking is cancelled, make the tool available again.
    if (returnStatus === 'Returned' || bookingStatus === 'Cancelled') {
      if (booking.toolId.match(/^[0-9a-fA-F]{24}$/)) {
        await Tool.findByIdAndUpdate(booking.toolId, { isAvailable: true });
      }
      await Notification.create({
        userId: booking.userId,
        title:
          bookingStatus === 'Cancelled'
            ? 'Booking Cancelled'
            : 'Tool Available Again',
        message:
          bookingStatus === 'Cancelled'
            ? `Your booking for ${booking.toolName} was cancelled.`
            : `${booking.toolName} has been marked returned and is now available for rent.`,
        type: 'tool_availability',
        relatedBookingId: booking._id.toString(),
        relatedToolId: booking.toolId,
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Booking updated successfully.',
      data: booking,
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

// DELETE /api/bookings/:id
const deleteBooking = async (req, res) => {
  try {
    const booking = await Booking.findByIdAndDelete(req.params.id);
    if (!booking) {
      return res
        .status(404)
        .json({ success: false, message: 'Booking not found.' });
    }
    return res.status(200).json({
      success: true,
      message: 'Booking deleted successfully.',
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

module.exports = {
  createBooking,
  getBookings,
  getUserBookings,
  getBookingById,
  updateBooking,
  deleteBooking,
};
