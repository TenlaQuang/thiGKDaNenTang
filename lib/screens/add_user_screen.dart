import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/firestore_service.dart';
import 'dart:io' show File;

class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final FirestoreService _firestore = FirestoreService();

  // THAY ĐỔI: Thêm FormKey
  final _formKey = GlobalKey<FormState>();

  // Controller
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Ảnh (Giữ nguyên)
  XFile? _pickedImage;
  Uint8List? _webImageBytes;

  // THAY ĐỔI: Thêm state loading
  bool _isLoading = false;

  // Chọn ảnh (Giữ nguyên logic của bạn)
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImageBytes = bytes;
          _pickedImage = pickedFile;
        });
      } else {
        setState(() {
          _pickedImage = pickedFile;
        });
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // THAY ĐỔI: Thêm màu nền
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Thêm người dùng'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 2,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: SingleChildScrollView(
        // THAY ĐỔI: Tăng padding
        padding: const EdgeInsets.all(24.0),
        // THAY ĐỔI: Bọc trong Form
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Avatar + Pick Image
              GestureDetector(
                onTap: _pickImage,
                // THAY ĐỔI: Tăng kích thước khu vực avatar
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: _buildAvatar(),
                ),
              ),
              const SizedBox(height: 30),

              // Username
              // THAY ĐỔI: Dùng TextFormField + _buildInputDecoration
              TextFormField(
                controller: _usernameController,
                decoration: _buildInputDecoration(
                  labelText: 'Tên người dùng',
                  icon: Icons.person_outline,
                ),
                validator: (v) => v!.isEmpty ? 'Vui lòng nhập tên người dùng' : null,
              ),
              const SizedBox(height: 16),

              // Email
              TextFormField(
                controller: _emailController,
                decoration: _buildInputDecoration(
                  labelText: 'Email',
                  icon: Icons.email_outlined,
                ),
                keyboardType: TextInputType.emailAddress,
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

              // Password
              TextFormField(
                controller: _passwordController,
                decoration: _buildInputDecoration(
                  labelText: 'Mật khẩu',
                  icon: Icons.lock_outline_rounded,
                ),
                obscureText: true,
                validator: (v) => v!.isEmpty ? 'Vui lòng nhập mật khẩu' : null,
              ),
              const SizedBox(height: 40),

              // Nút Thêm
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  // THAY ĐỔI: Style nút
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  // THAY ĐỔI: Thêm check loading
                  onPressed: _isLoading ? null : _addUser,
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
                    'THÊM NGƯỜI DÙNG',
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

  // THAY ĐỔI: "Tút" lại Avatar y hệt EditScreen
  Widget _buildAvatar() {
    ImageProvider? imageProvider;

    if (kIsWeb && _webImageBytes != null) {
      imageProvider = MemoryImage(_webImageBytes!);
    } else if (!kIsWeb && _pickedImage != null) {
      imageProvider = FileImage(File(_pickedImage!.path));
    }

    return Stack(
      children: [
        CircleAvatar(
          radius: 60,
          backgroundColor: Colors.deepPurple[100],
          backgroundImage: imageProvider,
          child: imageProvider == null
              ? Icon(
            // Icon mặc định
            Icons.add_a_photo_outlined,
            size: 50,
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

  // THÊM NGƯỜI DÙNG (Cập nhật để dùng Form và _isLoading)
  Future<void> _addUser() async {
    // THAY ĐỔI: Check loading
    if (_isLoading) return;

    // THAY ĐỔI: Dùng Form Validate
    if (!_formKey.currentState!.validate()) {
      // Bỏ qua check thủ công, vì validator đã làm
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      // Logic gọi service của bạn giữ nguyên
      await _firestore.addUser(
        username,
        email,
        password,
        _pickedImage, // SẼ ĐƯỢC NÉN + BASE64 TRONG SERVICE
      );

      if (mounted) {
        _showSnackBar('Thêm người dùng thành công!', Colors.green);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Lỗi: $e', Colors.red);
      }
    } finally {
      // THAY ĐỔI: Luôn dừng loading
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  // THAY ĐỔI: Hàm trợ giúp style (y hệt EditScreen)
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
}