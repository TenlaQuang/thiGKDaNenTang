import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image/image.dart' as img_lib;
import 'package:image_picker/image_picker.dart';

class FirestoreService {
  final CollectionReference _users =
  FirebaseFirestore.instance.collection('users');

  // Nén và chuyển ảnh thành base64
  Future<String?> _compressAndEncodeImage(XFile? file) async {
    if (file == null) return null;

    try {
      final bytes = await file.readAsBytes();
      final image = img_lib.decodeImage(bytes);
      if (image == null) return null;

      final resized = img_lib.copyResize(image, width: 150);
      final compressed = img_lib.encodeJpg(resized, quality: 85);
      return base64Encode(compressed);
    } catch (e) {
      print('Lỗi nén ảnh: $e');
      return null;
    }
  }

  // THÊM USER
  Future<void> addUser(
      String username,
      String email,
      String password,
      XFile? imageFile,
      ) async {
    final imageBase64 = await _compressAndEncodeImage(imageFile);

    await _users.add({
      'username': username,
      'email': email,
      'password': password,
      'image': imageBase64,
    });
  }

  // LẤY DANH SÁCH USER (REAL-TIME)
  Stream<QuerySnapshot> getUsers() {
    return _users.snapshots();
  }

  // CẬP NHẬT USER
  Future<void> updateUser(
      String id,
      Map<String, dynamic> data,
      ) async {
    await _users.doc(id).update(data);
  }

  // XÓA USER
  Future<void> deleteUser(String id) async {
    await _users.doc(id).delete();
  }
}