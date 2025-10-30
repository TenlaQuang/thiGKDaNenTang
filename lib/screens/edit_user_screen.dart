import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img_lib;
import '../services/firestore_service.dart';

class EditUserScreen extends StatefulWidget {
  final String userId;
  final Map<String, dynamic> initialData;

  const EditUserScreen({
    super.key,
    required this.userId,
    required this.initialData,
  });

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firestore = FirestoreService();

  XFile? _pickedImage;
  String? _currentImage;

  bool _isLoading = false; // THAY ĐỔI: Thêm state loading

  @override
  void initState() {
    super.initState();
    _usernameController.text = widget.initialData['username'] ?? '';
    _emailController.text = widget.initialData['email'] ?? '';
    _passwordController.text = widget.initialData['password'] ?? '';
    _currentImage = widget.initialData['image'];
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70); // THAY ĐỔI: Thêm imageQuality
    if (file != null) {
      setState(() => _pickedImage = file);
    }
  }

  Future<String?> _compressAndEncodeImage(XFile? file) async {
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final image = img_lib.decodeImage(bytes);
    if (image == null) return null;
    final resized = img_lib.copyResize(image, width: 200); // THAY ĐỔI: Kích thước resize
    final compressed = img_lib.encodeJpg(resized, quality: 80); // THAY ĐỔI: Chất lượng nén
    return base64Encode(compressed);
  }

  // THAY ĐỔI: Hàm _buildAvatar đã được "tút" lại
  Widget _buildAvatar() {
    ImageProvider? imageProvider;
    // Ưu tiên ảnh mới chọn
    if (_pickedImage != null) {
      return FutureBuilder<Uint8List>(
        future: _pickedImage!.readAsBytes(),
        builder: (ctx, snapshot) {
          if (snapshot.hasData) {
            imageProvider = MemoryImage(snapshot.data!);
          } else if (snapshot.hasError) {
            imageProvider = null; // Fallback
          }
          return _buildCircleAvatarWithOverlay(imageProvider);
        },
      );
    }
    // Sau đó đến ảnh hiện tại từ Firestore
    if (_currentImage != null && _currentImage!.isNotEmpty) {
      try {
        final bytes = base64Decode(_currentImage!);
        imageProvider = MemoryImage(bytes);
      } catch (e) {
        // print('Error decoding current image: $e'); // Để debug nếu cần
      }
    }
    // Mặc định hoặc khi có lỗi
    return _buildCircleAvatarWithOverlay(imageProvider);
  }

  // THAY ĐỔI: Hàm trợ giúp để tạo CircleAvatar có overlay icon camera
  Widget _buildCircleAvatarWithOverlay(ImageProvider? imageProvider) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 60, // Tăng kích thước avatar
          backgroundColor: Colors.deepPurple[100],
          backgroundImage: imageProvider,
          child: imageProvider == null
              ? Icon(
            Icons.person_outline, // Icon mặc định khi không có ảnh
            size: 60,
            color: Colors.deepPurple[400],
          )
              : null,
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.deepPurple,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            // THAY ĐỔI: Icon camera
            child: const Icon(
              Icons.camera_alt_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _updateUser() async {
    if (!_formKey.currentState!.validate()) return;

    if (_isLoading) return; // THAY ĐỔI: Tránh nhấn nhiều lần

    setState(() {
      _isLoading = true; // THAY ĐỔI: Bắt đầu loading
    });

    try {
      final imageBase64 = await _compressAndEncodeImage(_pickedImage);

      final data = <String, dynamic>{
        'username': _usernameController.text.trim(),
        'email': _emailController.text.trim(),
        'password': _passwordController.text,
        'image': imageBase64 ?? _currentImage,
      };

      await _firestore.updateUser(widget.userId, data);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cập nhật người dùng thành công!'),
            backgroundColor: Colors.green, // THAY ĐỔI: Màu xanh cho thành công
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cập nhật thất bại: $e'), // THAY ĐỔI: Thông báo lỗi rõ hơn
            backgroundColor: Colors.red, // THAY ĐỔI: Màu đỏ cho lỗi
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false; // THAY ĐỔI: Dừng loading
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // THAY ĐỔI: Nền hơi xám
      appBar: AppBar(
        title: const Text('Sửa người dùng'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 2,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: SingleChildScrollView( // THAY ĐỔI: Bọc bằng SingleChildScrollView
        padding: const EdgeInsets.all(24), // THAY ĐỔI: Tăng padding
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // THAY ĐỔI: Tăng kích thước khu vực avatar
              GestureDetector(
                onTap: _pickImage,
                child: SizedBox(
                  width: 120, // Kích thước tổng thể của avatar
                  height: 120,
                  child: _buildAvatar(),
                ),
              ),
              const SizedBox(height: 30), // THAY ĐỔI: Tăng khoảng cách

              // THAY ĐỔI: "Tút" lại TextFormField
              TextFormField(
                controller: _usernameController,
                decoration: _buildInputDecoration(
                  labelText: 'Tên người dùng',
                  icon: Icons.person_outline,
                ),
                validator: (v) => v!.isEmpty ? 'Vui lòng nhập tên người dùng' : null,
              ),
              const SizedBox(height: 16), // THAY ĐỔI: Khoảng cách

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress, // THAY ĐỔI: Loại bàn phím
                decoration: _buildInputDecoration(
                  labelText: 'Email',
                  icon: Icons.email_outlined,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập email';
                  }
                  // Đây là RegEx kiểm tra cấu trúc email
                  final emailRegex = RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$");

                  if (!emailRegex.hasMatch(value.trim())) {
                    return 'Email không hợp lệ (ví dụ: name@domain.com)';
                  }
                  return null; // Hợp lệ
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: _buildInputDecoration(
                  labelText: 'Mật khẩu',
                  icon: Icons.lock_outline_rounded,
                ),
                validator: (v) => v!.isEmpty ? 'Vui lòng nhập mật khẩu' : null,
              ),
              const SizedBox(height: 40), // THAY ĐỔI: Tăng khoảng cách

              // THAY ĐỔI: "Tút" lại ElevatedButton
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  onPressed: _isLoading ? null : _updateUser, // THAY ĐỔI: Disable khi loading
                  child: _isLoading
                      ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  )
                      : const Text(
                    'CẬP NHẬT',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // THAY ĐỔI: Hàm trợ giúp để tạo InputDecoration
  InputDecoration _buildInputDecoration({
    required String labelText,
    required IconData icon,
  }) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.deepPurple[200]),
      labelText: labelText,
      labelStyle: TextStyle(color: Colors.grey[600]),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}