const express = require('express');
const router = express.Router();
const multer = require('multer');
const path = require('path');
const fs = require('fs'); // Node.js built-in file system module
const auth = require('../middleware/auth'); // Your authentication middleware
const Photo = require('../models/Photo'); // Photo Mongoose model

// --- Multer Storage Configuration ---
// This configures where and how files are stored.
const storage = multer.diskStorage({
    destination: (req, file, cb) => {
        // Create a unique directory for each user to store their photos
        const userId = req.user.id; // Assuming user ID is available from auth middleware
        const uploadPath = path.join(__dirname, '../uploads', userId); // Path: /backend/uploads/user_id/

        // Create the directory if it doesn't exist
        fs.mkdirSync(uploadPath, { recursive: true });
        cb(null, uploadPath);
    },
    filename: (req, file, cb) => {
        // Use a unique name for the file to prevent conflicts
        // e.g., user-id-timestamp.jpeg
        const userId = req.user.id;
        const fileExtension = path.extname(file.originalname); // e.g., .jpeg
        const fileName = `${userId}-${Date.now()}${fileExtension}`;
        cb(null, fileName);
    },
});

// Filter to accept only image files
const fileFilter = (req, file, cb) => {
    if (file.mimetype.startsWith('image/')) {
        cb(null, true);
    } else {
        cb(new Error('Only image files are allowed!'), false);
    }
};

// Initialize multer upload middleware
const upload = multer({
    storage: storage,
    fileFilter: fileFilter,
    limits: {
        fileSize: 5 * 1024 * 1024 // 5MB file size limit
    }
});

// --- API Endpoints ---

// @route   POST /api/photo/upload
// @desc    Upload a photo, save it, and send to AI model
// @access  Private (requires authentication)
router.post('/upload', auth, upload.single('photo'), async (req, res) => {
    try {
        // req.file contains information about the uploaded file
        if (!req.file) {
            return res.status(400).json({ message: 'No file uploaded.' });
        }

        const userId = req.user.id; // User ID from the auth middleware
        const imageUrl = `/uploads/${userId}/${req.file.filename}`; // Path accessible via static server

        // --- Stream 1: Save photo metadata to database ---
        const newPhoto = new Photo({
            userId: userId,
            imageUrl: imageUrl,
            originalFileName: req.file.originalname,
            // aiResult: 'Pending' // Initial state
        });
        await newPhoto.save();

        // --- Stream 2: Send photo to AI Model (Placeholder) ---
        // In a real application, you would send req.file.path or the image data
        // to an external AI service or an internal AI model.
        console.log(`Sending image ${req.file.path} to AI model for processing...`);
        // Example: await aiService.processImage(req.file.path, newPhoto._id);
        // For now, we just simulate a delay and update a placeholder result.
        // await new Promise(resolve => setTimeout(resolve, 2000)); // Simulate AI processing time
        // newPhoto.aiResult = 'AI processing complete: detected objects [car, tree]';
        // await newPhoto.save(); // Save AI result back to DB

        res.status(201).json({
            message: 'Photo uploaded and processing initiated successfully!',
            photo: newPhoto,
            filePath: imageUrl, // Confirm the accessible path
        });

    } catch (err) {
        if (err instanceof multer.MulterError) {
            // Handle Multer-specific errors (e.g., file size limit)
            if (err.code === 'LIMIT_FILE_SIZE') {
                return res.status(400).json({ message: 'File too large. Max 5MB allowed.' });
            }
            return res.status(400).json({ message: err.message });
        }
        console.error(err.message);
        res.status(500).send('Server error');
    }
});

// @route   GET /api/photo/user/:userId
// @desc    Get all photos for a specific user
// @access  Private (requires authentication, ensure user can only access their own photos)
router.get('/user/:userId', auth, async (req, res) => {
    try {
        const targetUserId = req.params.userId;
        const authenticatedUserId = req.user.id;

        // Ensure user can only retrieve their own photos
        if (targetUserId !== authenticatedUserId) {
            return res.status(403).json({ message: 'Access denied. You can only view your own photos.' });
        }

        const photos = await Photo.find({ userId: targetUserId }).sort({ uploadedAt: -1 });
        res.json(photos);
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server error');
    }
});

module.exports = router;