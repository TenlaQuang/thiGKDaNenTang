import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/firestore_service.dart';
import 'dart:io' show File;

class EditUserScreen extends StatefulWidget {
  final String id;
  final String username;
  final String email;
  final String password;
  final String? image;

  const EditUserScreen({
    super.key,
    required this.id,
    required this.username,
    required this.email,
    required this.password,
    this.image,
  });

  @override
  _EditUserScreenState createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final FirestoreService _firestore = FirestoreService();
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;

  XFile? _newImageFile;
  Uint8List? _webImageBytes;
  String? _existingImage;

  @override
  void initState() {
    super.initState();
    // ĐÚNG: Gán giá trị ban đầu
    _usernameController = TextEditingController(text: widget.username);
    _emailController = TextEditingController(text: widget.email);
    _passwordController = TextEditingController(text: widget.password);
    _existingImage = widget.image;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImageBytes = bytes;
          _newImageFile = pickedFile;
        });
      } else {
        setState(() {
          _newImageFile = pickedFile;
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
      appBar: AppBar(title: const Text('Edit User')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: _usernameController, decoration: const InputDecoration(labelText: 'Username')),
              TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
              TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Password')),
              const SizedBox(height: 16),
              _buildImagePreview(),
              ElevatedButton(onPressed: _pickImage, child: const Text('Pick New Image')),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (_usernameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
                    return;
                  }

                  await _firestore.updateUser(
                    widget.id,
                    _usernameController.text,
                    _emailController.text,
                    _passwordController.text,
                    _newImageFile,
                  );

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User updated!')));
                    Navigator.pop(context);
                  }
                },
                child: const Text('Update'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_newImageFile != null) {
      if (kIsWeb && _webImageBytes != null) {
        return Image.memory(_webImageBytes!, height: 120, fit: BoxFit.cover);
      } else if (!kIsWeb) {
        return Image.file(File(_newImageFile!.path), height: 120, fit: BoxFit.cover);
      }
    } else if (_existingImage != null) {
      return Image.network(_existingImage!, height: 120, fit: BoxFit.cover);
    }
    return const Text('No image');
  }
}