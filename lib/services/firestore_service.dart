import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:flutter/foundation.dart' show kIsWeb;

class FirestoreService {
  final CollectionReference _users = FirebaseFirestore.instance.collection('users');
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Thêm user
  Future<void> addUser(
    String username,
    String email,
    String password,
    XFile? imageFile,
  ) async {
    String? imageUrl = await _uploadImage(imageFile);
    await _users.add({
      'username': username,
      'email': email,
      'password': password,
      'image': imageUrl,
    });
  }

  // Sửa user
  Future<void> updateUser(
    String id,
    String username,
    String email,
    String password,
    XFile? imageFile,
  ) async {
    String? imageUrl = await _uploadImage(imageFile);

    Map<String, dynamic> updateData = {
      'username': username,
      'email': email,
      'password': password,
    };

    if (imageUrl != null) {
      updateData['image'] = imageUrl;
    }

    await _users.doc(id).update(updateData);
  }

  // Xóa user
  Future<void> deleteUser(String id) async {
    await _users.doc(id).delete();
  }

  // Lấy danh sách
  Stream<QuerySnapshot> getUsers() {
    return _users.snapshots();
  }

  // Hàm upload ảnh hỗ trợ cả mobile & web
  Future<String?> _uploadImage(XFile? imageFile) async {
    if (imageFile == null) return null;

    try {
      String fileName = path.basename(imageFile.path);
      Reference ref = _storage.ref().child('user_images/$fileName');

      UploadTask uploadTask;

      if (kIsWeb) {
        // Web: dùng putData
        final bytes = await imageFile.readAsBytes();
        uploadTask = ref.putData(bytes);
      } else {
        // Mobile: dùng putFile
        uploadTask = ref.putFile(File(imageFile.path));
      }

      final snapshot = await uploadTask.whenComplete(() => null);
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }
}