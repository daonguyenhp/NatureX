import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/profile_model.dart';
import '../services/config.dart'; // Nơi chứa các URL API

class ProfileProvider with ChangeNotifier {
  Profile? _profile;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters để UI có thể truy cập vào trạng thái một cách an toàn
  Profile? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Hàm private để quản lý trạng thái loading
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Lấy profile của người dùng hiện tại
  Future<void> getMyProfile(String token) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final response = await http.get(
        Uri.parse(getProfileUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        // Backend có thể trả về profile: null nếu chưa tạo
        if (responseData['profile'] != null) {
          _profile = Profile.fromJson(responseData['profile']);
        } else {
          _profile = null; // Chưa có profile
        }
      } else {
        final errorData = json.decode(response.body);
        _errorMessage = errorData['message'] ?? 'Failed to load profile.';
        _profile = null;
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
       _profile = null;
    } finally {
      _setLoading(false);
    }
  }

  // Tạo profile mới
  Future<bool> createProfile({
    required String token,
    required String fullName,
    String? bio,
    String? address,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final response = await http.post(
        Uri.parse(createProfileUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'fullName': fullName,
          'bio': bio,
          'address': address,
        }),
      );

      if (response.statusCode == 201) {
        final responseData = json.decode(response.body);
        _profile = Profile.fromJson(responseData['profile']);
        return true; // Thành công
      } else {
        final errorData = json.decode(response.body);
        _errorMessage = errorData['message'] ?? 'Failed to create profile.';
        return false; // Thất bại
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Cập nhật profile đã có
  Future<bool> updateProfile({
    required String token,
    required String fullName,
    String? bio,
    String? address,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final response = await http.put(
        Uri.parse(updateProfileUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'fullName': fullName,
          'bio': bio,
          'address': address,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        _profile = Profile.fromJson(responseData['profile']);
        return true; // Thành công
      } else {
        final errorData = json.decode(response.body);
        _errorMessage = errorData['message'] ?? 'Failed to update profile.';
        return false; // Thất bại
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }
}