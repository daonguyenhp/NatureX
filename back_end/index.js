require('dotenv').config();

const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const authRoutes = require('./routes/auth.router');
const userRoutes = require('./routes/user.router');
const photoRoutes = require('./routes/photo.router');
const path = require('path');



const app = express();
const PORT = process.env.PORT || 3000;

mongoose.connect(process.env.MONGO_URI, {
  useNewUrlParser: true,
  useUnifiedTopology: true,
})
.then(() => console.log('🙇 MongoDB connected'))
.catch(err => console.error('❌ MongoDB connection error:', err));

// Middleware
app.use(cors()); // Enable CORS for all origins
app.use(express.json()); // Body parser for JSON requests

// Serve static files from the 'uploads' directory
// This will allow access to images via URLs like http://localhost:3000/uploads/user_id/image.jpg
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/user', userRoutes); 
app.use('/api/photo', photoRoutes);

// Basic route for testing
app.get('/', (req, res) => {
    res.send('🥹 Backend API is running!');
});

// Middleware for error handling
app.use((err, req, res, next) => {
    console.error(err.stack);
    res.status(500).json({ status: false, message: 'Server Error', error: err.message });
});

// Start the server
app.listen(PORT, () => {
    console.log(`😭 Server running on port ${PORT}`);
});

