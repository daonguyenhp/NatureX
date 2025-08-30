import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:springr/main.dart';
import 'package:springr/services/config.dart';
import 'package:springr/utils/constants.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;

  // Biến state để lưu ảnh đã chụp
  XFile? _capturedImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Đảm bảo biến `cameras` toàn cục (từ main.dart) có dữ liệu
    if (cameras.isEmpty) {
      // Nếu không có camera, hiển thị lỗi và không làm gì thêm
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showMessageSnackBar('No cameras available.');
        Navigator.of(context).pop();
      });
      return;
    }

    // Khởi tạo CameraController
    _controller = CameraController(
      cameras[0], // Dùng camera sau
      ResolutionPreset.high, // Chất lượng ảnh cao
    );

    // Khởi tạo controller, đây là một Future
    _initializeControllerFuture = _controller.initialize().catchError((e) {
      if (mounted) {
        _showMessageSnackBar('Camera error: ${e is CameraException ? e.description : e.toString()}');
      }
    });
  }

  @override
  void dispose() {
    // Hủy controller khi widget bị loại bỏ để giải phóng tài nguyên
    _controller.dispose();
    super.dispose();
  }

  // --- HÀM XỬ LÝ LOGIC ---

  /// Chụp một bức ảnh và cập nhật UI để hiển thị preview
  Future<void> _takePicture() async {
    if (!_controller.value.isInitialized) {
      _showMessageSnackBar('Camera not ready.');
      return;
    }
    try {
      final image = await _controller.takePicture();
      setState(() {
        _capturedImage = image;
      });
    } catch (e) {
      _showMessageSnackBar('Failed to take picture: $e');
    }
  }

  /// Bắt đầu quá trình upload ảnh đã chụp lên server
  Future<void> _uploadCapturedImage() async {
    if (_capturedImage == null) return;

    setState(() { _isLoading = true; });

    // Gọi hàm upload chi tiết
    await _uploadImage(File(_capturedImage!.path));

    if (mounted) {
      setState(() { _isLoading = false; });
    }
  }

  /// Quay lại màn hình camera để chụp lại
  void _retakePicture() {
    setState(() {
      _capturedImage = null; // Xóa ảnh đã chụp, UI sẽ tự động build lại màn hình camera
    });
  }
  
  /// Hàm chi tiết để upload file ảnh lên backend
  Future<void> _uploadImage(File imageFile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        _showMessageSnackBar('Authentication token not found.');
        return;
      }

      var request = http.MultipartRequest('POST', Uri.parse(uploadPhotoUrl));
      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(await http.MultipartFile.fromPath(
        'photo',
        imageFile.path,
        filename: path.basename(imageFile.path),
        contentType: MediaType('image', 'jpeg'),
      ));

      var response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final decodedResponse = jsonDecode(responseBody);

      if (response.statusCode == 201) {
        print('Upload successful: $decodedResponse');
        if (mounted) {
          Navigator.of(context).pop(); // Quay về màn hình trước sau khi upload thành công
          _showMessageSnackBar('Image uploaded successfully!', isError: false);
        }
      } else {
        print('Upload failed: ${decodedResponse['message'] ?? 'Unknown server error'}');
        _showMessageSnackBar('Image upload failed: ${decodedResponse['message'] ?? 'Server error'}');
      }
    } catch (e) {
      print('Error during upload: $e');
      _showMessageSnackBar('A network or system error occurred during upload.');
    }
  }

  // --- CÁC WIDGET GIAO DIỆN ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(_capturedImage == null ? 'Take a picture' : 'Preview'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        // Chỉ hiển thị nút back/close khi đang ở màn hình camera
        leading: _capturedImage == null
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        automaticallyImplyLeading: false,
      ),
      body: _buildCameraBody(),
    );
  }

  /// Quyết định hiển thị camera preview hoặc ảnh đã chụp
  Widget _buildCameraBody() {
    // Trường hợp 1: Chưa chụp ảnh -> Hiển thị camera
    if (_capturedImage == null) {
      return FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            // Hiển thị camera và nút chụp
            return Stack(
              alignment: Alignment.center,
              children: [
                CameraPreview(_controller),
                Positioned(
                  bottom: 30,
                  child: FloatingActionButton.large(
                    onPressed: _takePicture,
                    backgroundColor: Colors.white,
                    child: const Icon(Icons.camera_alt, color: Colors.black, size: 40),
                  ),
                ),
              ],
            );
          } else {
            // Hiển thị loading trong khi camera đang khởi tạo
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }
        },
      );
    }
    // Trường hợp 2: Đã chụp ảnh -> Hiển thị ảnh preview và các tùy chọn
    else {
      return Stack(
        alignment: Alignment.center,
        children: [
          // Hiển thị ảnh đã chụp
          Image.file(
            File(_capturedImage!.path),
            fit: BoxFit.contain, // Hiển thị toàn bộ ảnh
          ),
          // Hiển thị vòng xoay loading nếu đang upload
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          // Các nút tùy chọn "Retake" và "Use Photo"
          Positioned(
            bottom: 30,
            left: 30,
            right: 30,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _retakePicture,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retake'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _uploadCapturedImage,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Use Photo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor, // Dùng màu chính của bạn
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          )
        ],
      );
    }
  }

  void _showMessageSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }
}