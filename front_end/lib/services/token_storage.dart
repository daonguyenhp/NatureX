import 'package:shared_preferences/shared_preferences.dart';

// Lớp này chứa các phương thức tĩnh để dễ dàng truy cập từ bất kỳ đâu trong ứng dụng
class TokenStorage {
  // Khóa để lưu trữ token trong SharedPreferences
  static const String _tokenKey = 'auth_token';

  // Lưu token vào bộ nhớ cục bộ
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Lấy token từ bộ nhớ cục bộ
  // Trả về String? (có thể null nếu không tìm thấy token)
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Xóa token khỏi bộ nhớ cục bộ (dùng cho chức năng đăng xuất)
  static Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}