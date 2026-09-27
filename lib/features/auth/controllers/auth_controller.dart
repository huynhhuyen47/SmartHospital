import 'package:flutter/material.dart';
import '../../../models/user_model.dart';
import '../../../services/mock_auth_service.dart';

class AuthController {
  final MockAuthService _mockAuthService = MockAuthService();

  Future<bool> login(String usernameOrCccd, String password, BuildContext context) async {
    try {
      bool success = await _mockAuthService.login(usernameOrCccd, password);
      if (!success) {
        throw Exception('Sai tài khoản hoặc mật khẩu.');
      }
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
    // Không dùng Firestore nữa nên tạm thời trả về false hoặc hiện thông báo
    if (context != null) {
      _showErrorDialog(context, 'Chức năng đăng ký đang bảo trì (chế độ Mock).');
    }
    return false;
  }
  
  Future<void> logout() async {
    await _mockAuthService.logout();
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
