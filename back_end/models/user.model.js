const mongoose = require('mongoose');
const bcrypt = require('bcrypt');

const { Schema } = mongoose;

const userSchema = new Schema({
  email: {
    type: String,
    lowercase: true,
    required: [true, 'Email is required'],
    unique: true,
    match: [/\S+@\S+\.\S+/, 'Email is invalid'],
  },
  phonenumber: {
    type: String,
    required: [true, 'Phone number is required'],
    unique: true,
  },
  password: {
    type: String,
    required: [true, 'Password is required'],
  },
});

// Middleware để hash mật khẩu trước khi lưu
userSchema.pre('save', async function(next) {
  const user = this;
  try {
    if (!user.isModified('password')) {
      return next();
    }
    const salt = await bcrypt.genSalt(10);
    const hashpass = await bcrypt.hash(user.password, salt);
    user.password = hashpass;
    next();
  } catch (err) {
    return next(err);
  }
});

// Phương thức để so sánh mật khẩu
userSchema.methods.comparePassword = async function(userPassword) {
  try {
    return await bcrypt.compare(userPassword, this.password);
  } catch (err) {
    throw err;
  }
};

const profileSchema = new Schema({
    userId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',
        required: true,
        unique: true
    },
    fullName: {
        type: String,
        required: true
    },
    bio: { type: String, default: '' },
    address: { type: String, default: '' },
    createdAt: { type: Date, default: Date.now }
});


// ✅ THAY ĐỔI QUAN TRỌNG:
// Thay vì dùng `db.model`, chúng ta dùng `mongoose.model`.
// Mongoose sẽ tự động sử dụng kết nối đã được tạo trong file index.js.
const UserModel = mongoose.model('User', userSchema);
const ProfileModel = mongoose.model('Profile', profileSchema);

module.exports = { UserModel, ProfileModel };