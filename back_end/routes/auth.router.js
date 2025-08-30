const router = require('express').Router();
const UserController = require('../controllers/user.controller');

// @route   POST /api/auth/register
// @desc    Register a new user
// @access  Public
router.post('/register', UserController.register);

// @route   POST /api/auth/login
// @desc    Login a user and get a token
// @access  Public
router.post('/login', UserController.login);

module.exports = router;