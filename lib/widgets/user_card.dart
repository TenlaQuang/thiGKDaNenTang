import 'dart:convert';
import 'package:flutter/material.dart';

class UserCard extends StatelessWidget {
  final String id;
  final String username;
  final String email;
  final String password;
  final String? image;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const UserCard({
    super.key,
    required this.id,
    required this.username,
    required this.email,
    required this.password,
    this.image,
    this.onEdit,
    this.onDelete,
  });

  // THÊM HÀM NÀY (An toàn, không thay đổi cấu trúc)
  String _getInitials(String username) {
    if (username.isEmpty) return '?';
    return username.trim()[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      // THAY ĐỔI: "Đậm" Card lên
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      elevation: 5, // Tăng độ nổi
      shadowColor: Colors.deepPurple.withOpacity(0.2), // Thêm bóng
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12), // Bo góc (an toàn)
      ),

      // CẤU TRÚC GỐC: Giữ nguyên ListTile
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),

        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8.0), // Bo 8 độ
          child: _buildAvatar(),
        ),

        title: Text(
          username,
          // THAY ĐỔI: "Đậm" chữ lên
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            // THAY ĐỔI: "Tút" lại text
            Text(
              email,
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 4),
            Text(
              'Password: $password',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // THAY ĐỔI: "Tút" lại icon (an toàn)
            IconButton(
              icon: Icon(Icons.edit_outlined, color: Colors.blue[700]),
              onPressed: onEdit,
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.red[700]),
              onPressed: onDelete,
            ),
          ],
        ),
        onTap: onEdit, // Thêm cho tiện
      ),
    );
  }

  // CẤU TRÚC GỐC: Giữ nguyên hàm _buildAvatar
  Widget _buildAvatar() {
    if (image != null && image!.isNotEmpty) {
      try {
        final bytes = base64Decode(image!);
        // CẤU TRÚC GỐC: Giữ nguyên Image.memory
        return Image.memory(
          bytes,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _defaultAvatar(),
        );
      } catch (e) {
        return _defaultAvatar();
      }
    }
    return _defaultAvatar();
  }

  // THAY ĐỔI: Chỉ "tút" lại nội dung bên trong _defaultAvatar
  Widget _defaultAvatar() {
    // CẤU TRÚC GỐC: Giữ nguyên Container
    return Container(
      width: 50,
      height: 50,
      // THAY ĐỔI: Màu nền
      color: Colors.deepPurple[100],
      // THAY ĐỔI: Thay Icon bằng Text
      child: Center(
        child: Text(
          _getInitials(username), // Đây là chữ 'A' của bạn
          style: const TextStyle(
            color: Colors.deepPurple,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
    );
  }
}