import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'admin_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _auth = AuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>(); // Thêm key để validate (nếu cần)

  // THAY ĐỔI: Thêm state loading để cải thiện UX
  bool _isLoading = false;

  // Tách logic xử lý login ra một hàm riêng cho sạch
  Future<void> _handleLogin() async {
    // Nếu đang load thì không làm gì cả
    if (_isLoading) return;

    // Bắt đầu loading
    setState(() {
      _isLoading = true;
    });

    try {
      var user = await _auth.login(
        _emailController.text.trim(), // Thêm .trim() cho chắc
        _passwordController.text.trim(),
      );

      if (user != null) {
        // Đăng nhập thành công
        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AdminScreen()),
          );
        }
      } else {
        // Đăng nhập thất bại
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đăng nhập thất bại. Vui lòng thử lại.'),
              // THAY ĐỔI: Thêm màu đỏ cho lỗi
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Xử lý nếu có lỗi (ví dụ: mất mạng)
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã xảy ra lỗi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      // Dù thành công hay thất bại, cũng dừng loading
      if (context.mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // THAY ĐỔI: Nền trắng cho sạch
      backgroundColor: Colors.white,
      body: SafeArea(
        // Bọc trong SingleChildScrollView để tránh lỗi khi bàn phím hiện
        child: SingleChildScrollView(
          child: Padding(
            // Tăng padding lên cho thoáng
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),

                  // THAY ĐỔI: Thêm Icon cho trực quan
                  Icon(
                    Icons.admin_panel_settings_rounded,
                    size: 100,
                    color: Colors.deepPurple,
                  ),
                  const SizedBox(height: 20),

                  // THAY ĐỔI: Thêm Title
                  Text(
                    'Admin Login',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // THAY ĐỔI: Thêm Subtitle
                  Text(
                    'Chào mừng bạn trở lại, vui lòng đăng nhập.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  // THAY ĐỔI: "Tút" lại TextField
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _buildInputDecoration(
                      hint: 'Email',
                      icon: Icons.email_outlined,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // THAY ĐỔI: "Tút" lại TextField
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: _buildInputDecoration(
                      hint: 'Password',
                      icon: Icons.lock_outline_rounded,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // THAY ĐỔI: "Tút" lại Button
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
                      // Logic cũ, chỉ thêm check _isLoading
                      onPressed: _handleLogin,
                      // THAY ĐỔI: Hiển thị vòng xoay khi đang login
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
                        'Login',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Hàm trợ giúp để tạo InputDecoration
  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.deepPurple[200]),
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[500]),
      filled: true,
      fillColor: Colors.grey[50], // Nền hơi xám cho đẹp
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none, // Không viền lúc bình thường
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        // Viền màu tím khi focus
        borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
      ),
    );
  }
}