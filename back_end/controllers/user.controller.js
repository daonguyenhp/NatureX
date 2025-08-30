// Import directly the models and services needed
const { UserModel, ProfileModel } = require('../models/user.model');
const { UserService } = require('../services/user.service');

exports.register = async (req, res, next) => {
    try {
        const { email, phonenumber, password } = req.body;

        // Check if all required fields are provided
        const existingUser = await UserService.checkUser(email, phonenumber);
        if (existingUser) {
            return res.status(400).json({ status: false, message: 'Email or phone number already exists' });
        }

        const newUser = await UserService.registerUser(email, phonenumber, password);
        res.status(201).json({ status: true, message: 'User registered successfully', userId: newUser._id });
    } catch (err) {
        next(err);
    }
}

exports.login = async (req, res, next) => {
    try {
        // Frontend sends email or phonenumber along with password
        const { email, phonenumber, password } = req.body;

        // Check if at least one identifier is provided
        if (!password) {
            return res.status(400).json({ status: false, message: 'Password is required' });
        }
        
        // Found user by email or phonenumber
        const user = await UserService.checkUser(email, phonenumber);
        
        if (!user) {
            return res.status(401).json({ status: false, message: 'Invalid credentials' });
        }

        // Compare password
        const isMatch = await user.comparePassword(password);
        if (!isMatch) {
            return res.status(401).json({ status: false, message: 'Invalid credentials' });
        }

        // Make token data
        let tokenData = {
            user: {
                id: user._id,
            }
        };
        const token = await UserService.generateToken(tokenData, process.env.JWT_SECRET, process.env.JWT_EXPIRE);

        res.status(200).json({ status: true, token: token });

    } catch (err) {
        next(err);
    }
}

// =================== PROFILE CONTROLLERS ===================

exports.createProfile = async (req, res, next) => {
    try {
        const { fullName, bio, address } = req.body;
        // Take userId from auth middleware
        const userId = req.user.id; 

        const existingProfile = await ProfileModel.findOne({ userId });
        if (existingProfile) {
            return res.status(400).json({ status: false, message: 'Profile already exists for this user' });
        }

        const profile = new ProfileModel({ userId, fullName, bio, address });
        await profile.save();
        res.status(201).json({ status: true, message: 'Profile created successfully', profile });
    } catch (err) {
        next(err);
    }
};

exports.getMyProfile = async (req, res, next) => {
    try {
        const userId = req.user.id;
        const profile = await ProfileModel.findOne({ userId }).populate('userId', 'email phonenumber');
        
        if (!profile) {
            // If no profile found, return a message indicating so
            return res.status(200).json({ status: true, profile: null, message: 'Profile not found, please create one.' });
        }

        res.json({ status: true, profile });
    } catch (err) {
        next(err);
    }
};

exports.updateProfile = async (req, res, next) => {
    try {
        const userId = req.user.id;
        const { fullName, bio, address } = req.body;

        // Create an updates object to hold only provided fields
        const updates = { fullName, bio, address };

        const profile = await ProfileModel.findOneAndUpdate(
            { userId }, 
            { $set: updates }, // Use $set to update only provided fields
            { new: true, runValidators: true }
        );

        if (!profile) {
            return res.status(404).json({ status: false, message: 'Profile not found. Cannot update.' });
        }

        res.json({ status: true, message: 'Profile updated successfully', profile });
    } catch (err) {
        next(err);
    }
};