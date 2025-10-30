import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../widgets/user_card.dart'; // LOGIC CỦA BẠN GIỮ NGUYÊN
import 'add_user_screen.dart';
import 'edit_user_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final FirestoreService _firestore = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // THAY ĐỔI: Thêm màu nền để làm nổi bật Card
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Trang chủ'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 2, // THAY ĐỔI: Thêm chút bóng

        // THAY ĐỔI: Xóa nút 'actions' (logout) ở đây
      ),

      // THAY ĐỔI: Thêm Drawer (thanh trượt bên trái)
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header cho đẹp
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.deepPurple,
              ),
              child: Text(
                'Menu Quản trị',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Nút Logout
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.deepPurple),
              title: const Text('Đăng xuất', style: TextStyle(fontSize: 16)),
              onTap: () async {
                // BÊ NGUYÊN LOGIC LOGOUT CỦA BẠN VÀO ĐÂY

                // Đóng Drawer trước
                Navigator.pop(context);

                // HIỆN THÔNG BÁO
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã đăng xuất'),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 1),
                  ),
                );

                // ĐỢI 1 GIÂY CHO ĐẸP → SAU ĐÓ VỀ LOGIN
                await Future.delayed(const Duration(seconds: 1));

                // ĐIỀU HƯỚNG VỀ TRANG LOGIN + XÓA HẾT STACK
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
            ),
            // Bạn có thể thêm các ListTile khác ở đây (ví dụ: Cài đặt,...)
          ],
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.getUsers(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }

          // THAY ĐỔI: "Tút" lại trạng thái loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.deepPurple, // Cho đồng bộ
              ),
            );
          }

          // THAY ĐỔI: "Tút" lại trạng thái rỗng
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có người dùng nào',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  Text(
                    'Nhấn + để thêm người dùng mới',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          final users = snapshot.data!.docs;

          // LOGIC GỐC CỦA BẠN (GIỮ NGUYÊN 100%)
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final doc = users[index];
              final data = doc.data() as Map<String, dynamic>;

              // Gọi UserCard y hệt như code của bạn
              return UserCard(
                id: doc.id,
                username: data['username'] ?? 'Không tên',
                email: data['email'] ?? '',
                password: data['password'] ?? '',
                image: data['image'],
                onEdit: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditUserScreen(
                        userId: doc.id,
                        initialData: data,
                      ),
                    ),
                  );
                },
                onDelete: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Xóa người dùng?'),
                      content: Text('Xóa ${data['username']}?'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Hủy')),
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Xóa',
                                style: TextStyle(color: Colors.red))),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await _firestore.deleteUser(doc.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã xóa người dùng')),
                    );
                  }
                },
              );
            },
          );
        },
      ),

      // FloatingActionButton giữ nguyên
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddUserScreen()),
          );
        },
      ),
    );
  }
}