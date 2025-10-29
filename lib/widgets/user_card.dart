import 'package:flutter/material.dart';

class UserCard extends StatelessWidget {
  final String id;
  final String username;
  final String email;
  final String password;
  final String? image;

  const UserCard({
    super.key,
    required this.id,
    required this.username,
    required this.email,
    required this.password,
    this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: ListTile(
        leading: image != null
            ? Image.network(image!, width: 50, height: 50, fit: BoxFit.cover)
            : const Icon(Icons.person, size: 50),
        title: Text(username),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: $email'),
            Text('Password: $password'),  // Hiển thị theo yêu cầu
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                // Navigate to edit screen (sẽ implement ở admin_screen)
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                // Delete (sẽ implement)
              },
            ),
          ],
        ),
      ),
    );
  }
}