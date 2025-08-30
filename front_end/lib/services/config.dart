// Sử dụng hằng số cho base URL để dễ dàng thay đổi
const String baseUrl = "http://192.168.1.12:3000"; // QUAN TRỌNG: Hãy đảm bảo đây là IP của máy tính chạy backend

// Các endpoint được xây dựng từ base URL
const String registrationUrl = "$baseUrl/api/auth/register";
const String loginUrl = "$baseUrl/api/auth/login";
const String uploadPhotoUrl = "$baseUrl/api/photo/upload";

// Profile endpoints
const String createProfileUrl = "$baseUrl/api/user/profile";
const String getProfileUrl = "$baseUrl/api/user/profile";
const String updateProfileUrl = "$baseUrl/api/user/profile";

// Photo endpoints
const String getUserPhotosUrl = "$baseUrl/api/photo/user"; // Sẽ cần nối thêm userId khi gọi