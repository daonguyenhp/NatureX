const router = require('express').Router();
const UserController = require('../controllers/user.controller');
const auth = require('../middleware/auth'); // Middleware để kiểm tra token

// Các route dưới đây yêu cầu phải có token hợp lệ

// @route   POST /api/user/profile
// @desc    Create user profile
// @access  Private
router.post('/profile', auth, UserController.createProfile);

// @route   GET /api/user/profile
// @desc    Get current user's profile
// @access  Private
router.get('/profile', auth, UserController.getMyProfile);

// @route   PUT /api/user/profile
// @desc    Update current user's profile
// @access  Private
router.put('/profile', auth, UserController.updateProfile);

module.exports = router;