import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../models/user_model.dart';
import '../../../services/firebase/auth_service.dart';
import '../../../services/firebase/firestore_service.dart';

class AuthController {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  Future<bool> login(String usernameOrCccd, String password, BuildContext context) async {
    try {
      String email = usernameOrCccd.contains('@') 
          ? usernameOrCccd 
          : '$usernameOrCccd@bachmai.vn';
          
      await _authService.signInWithEmailAndPassword(email, password);
      return true;
    } catch (e) {
      _showErrorDialog(context, e.toString());
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String dob,
    required String cccd,
    required String phone,
    required String password,
    BuildContext? context,
  }) async {
    try {
      String email = '$cccd@bachmai.vn';
      
      UserCredential? credential = await _authService.signUpWithEmailAndPassword(email, password);
      
      if (credential != null && credential.user != null) {
        UserModel newUser = UserModel(
          uid: credential.user!.uid,
          fullName: fullName,
          phone: phone,
          email: email,
          cccd: cccd,
          bhxh: '',
          bloodType: '',
          dateOfBirth: dob,
          gender: '',
          address: '',
          emergencyContact:'',
        );
        
        try {
          await _firestoreService.saveUserRecord(newUser);
          return true;
        } catch (e) {
          // Xóa tài khoản Auth nếu lưu Firestore thất bại (Rollback)
          await credential.user!.delete();
          throw Exception('Lỗi khi lưu thông tin: $e');
        }
      }
      return false;
    } catch (e) {
      if (context != null) {
        _showErrorDialog(context, e.toString());
      }
      return false;
    }
  }
  
  Future<void> logout() async {
    await _authService.signOut();
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lỗi'),
        content: Text(message.replaceAll('Exception: ', '')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Đóng'),
          )
        ],
      ),
    );
  }
}
