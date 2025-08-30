const mongoose = require('mongoose');

const PhotoSchema = new mongoose.Schema({
    userId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User', // Refers to your User model
        required: true,
    },
    imageUrl: {
        type: String, // Path to the stored image
        required: true,
    },
    originalFileName: {
        type: String,
        required: true,
    },
    // You can add more fields here like metadata from AI or location info
    aiResult: {
        type: String, // Placeholder for AI model output
        default: null,
    },
    uploadedAt: {
        type: Date,
        default: Date.now,
    },
});

module.exports = mongoose.model('Photo', PhotoSchema);