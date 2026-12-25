const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const { connectDB } = require('./config/db');

const userRoutes = require('./routes/userRoutes');
const toolRoutes = require('./routes/toolRoutes');
const bookingRoutes = require('./routes/bookingRoutes');
const notificationRoutes = require('./routes/notificationRoutes');

dotenv.config();

const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());

app.get('/', (_req, res) => {
  res.json({
    success: true,
    message: 'GearShare API is running',
    collections: ['users', 'tools', 'bookings', 'notifications'],
  });
});

app.get('/api/health', (_req, res) => {
  res.json({ success: true, status: 'ok', timestamp: new Date().toISOString() });
});

app.use('/api/users', userRoutes);
app.use('/api/tools', toolRoutes);
app.use('/api/bookings', bookingRoutes);
app.use('/api/notifications', notificationRoutes);

const startServer = async () => {
  await connectDB();
  app.listen(PORT, () => {
    console.log(`GearShare backend server running on http://localhost:${PORT}`);
  });
};

startServer();
