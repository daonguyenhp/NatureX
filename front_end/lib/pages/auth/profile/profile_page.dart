import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:springr/utils/constants.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Giả sử bạn có các provider và service này
import '../../../providers/profile_provider.dart';
import '../../../services/token_storage.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isDataInitialized = false;

  @override
  void initState() {
    super.initState();
    // Tải profile ngay sau khi frame đầu tiên được build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _bioController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // Hàm tải dữ liệu profile từ provider
  Future<void> _loadProfile() async {
    // Reset cờ để cho phép dữ liệu mới được điền vào controller
    if (mounted) {
      setState(() {
        _isDataInitialized = false;
      });
    }
    final token = await TokenStorage.getToken();
    if (token != null && mounted) {
      // Gọi provider để fetch dữ liệu từ API
      await context.read<ProfileProvider>().getMyProfile(token);
    }
  }

  // Hàm gửi dữ liệu (tạo mới hoặc cập nhật)
  Future<void> _submitProfile() async {
    // Ẩn bàn phím
    FocusScope.of(context).unfocus();
    
    // Validate form
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final provider = context.read<ProfileProvider>();
    final token = await TokenStorage.getToken();
    if (token == null) return;

    // Kiểm tra xem nên tạo mới hay cập nhật
    final success = provider.profile != null
        ? await provider.updateProfile(
            token: token,
            fullName: _fullNameController.text.trim(),
            bio: _bioController.text.trim(),
            address: _addressController.text.trim(),
          )
        : await provider.createProfile(
            token: token,
            fullName: _fullNameController.text.trim(),
            bio: _bioController.text.trim(),
            address: _addressController.text.trim(),
          );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.profile != null
              ? 'Profile updated successfully!'
              : 'Profile created successfully!'),
          backgroundColor: Colors.green[700],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lắng nghe sự thay đổi từ ProfileProvider
    final profileProvider = context.watch<ProfileProvider>();

    // Chỉ cập nhật controller một lần sau khi dữ liệu được tải về
    if (profileProvider.profile != null && !_isDataInitialized) {
      _fullNameController.text = profileProvider.profile!.fullName;
      _bioController.text = profileProvider.profile!.bio ?? '';
      _addressController.text = profileProvider.profile!.address ?? '';
      _isDataInitialized = true;
    } else if (profileProvider.profile == null && !_isDataInitialized) {
        // Xử lý trường hợp profile là null (ví dụ: người dùng mới)
        _fullNameController.clear();
        _bioController.clear();
        _addressController.clear();
        _isDataInitialized = true; // Đánh dấu đã xử lý
    }


    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Profile', style: heading2Dark),
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadProfile,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _buildBody(profileProvider),
    );
  }

  // Widget build body chính, xử lý các trạng thái UI
  Widget _buildBody(ProfileProvider profileProvider) {
    // Hiển thị loading indicator khi đang tải dữ liệu lần đầu
    if (profileProvider.isLoading && !_isDataInitialized) {
      return const Center(child: CircularProgressIndicator(color: primaryColor));
    }

    return RefreshIndicator(
      onRefresh: _loadProfile,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: REdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildAvatarSection(),
              SizedBox(height: 32.h),
              if (profileProvider.errorMessage != null) ...[
                _buildErrorWidget(profileProvider.errorMessage!),
                SizedBox(height: 16.h),
              ],
              _buildTextField(
                controller: _fullNameController,
                labelText: 'Full Name',
                prefixIcon: Icons.person_outline,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your full name';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20.h),
              _buildTextField(
                controller: _bioController,
                labelText: 'Bio',
                prefixIcon: Icons.info_outline,
                maxLines: 3,
              ),
              SizedBox(height: 20.h),
              _buildTextField(
                controller: _addressController,
                labelText: 'Address',
                prefixIcon: Icons.location_on_outlined,
              ),
              SizedBox(height: 32.h),
              _buildSubmitButton(profileProvider),
            ],
          ),
        ),
      ),
    );
  }

  // Các widget con được tách ra để code sạch hơn
  Widget _buildAvatarSection() {
    return Column(
      children: [
        CircleAvatar(
          radius: 50.r,
          backgroundColor: primaryColor.withOpacity(0.1),
          child: Icon(Icons.person, size: 50.sp, color: primaryColor),
        ),
        SizedBox(height: 8.h),
        TextButton.icon(
          onPressed: () { /* TODO: Implement image picker */ },
          icon: const Icon(Icons.camera_alt, size: 18),
          label: const Text('Change Photo'),
          style: TextButton.styleFrom(foregroundColor: primaryColor),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData prefixIcon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      style: smallTextStyle,
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        prefixIcon: Icon(prefixIcon, color: secondaryTextColor),
        labelText: labelText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
        filled: true,
        fillColor: Colors.grey.shade100,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildSubmitButton(ProfileProvider profileProvider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: profileProvider.isLoading
            ? Container(
                width: 24,
                height: 24,
                padding: const EdgeInsets.all(2.0),
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              )
            : const Icon(Icons.save),
        label: Text(
          profileProvider.profile != null ? 'Save Changes' : 'Create Profile',
        ),
        onPressed: profileProvider.isLoading ? null : _submitProfile,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: REdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String message) {
    return Container(
      padding: REdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}