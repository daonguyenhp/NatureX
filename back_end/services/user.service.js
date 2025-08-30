const { UserModel } = require('../models/user.model');
const jwt = require('jsonwebtoken');

class UserService {
    static async registerUser(email, phonenumber, password) {
        try {
            const createUser = new UserModel({ email, phonenumber, password });
            return await createUser.save();
        } catch (err) {
            throw err;
        }
    }

    static async checkUser(email, phonenumber) {
        try {
            const query = {};
            if (email) {
                query.email = email;
            } else if (phonenumber) {
                query.phonenumber = phonenumber;
            } else {
                return null;
            }
            
            return await UserModel.findOne(query);
        } catch (err) {
            throw err;
        }
    }

    static async generateToken(tokenData, secretKey, jwt_expire) {
        // process.env.JWT_EXPIRE should be a string like "1h", "7d"
        return jwt.sign(tokenData, secretKey, { expiresIn: jwt_expire });
    }
}

// Export the UserService class
module.exports = { UserService };