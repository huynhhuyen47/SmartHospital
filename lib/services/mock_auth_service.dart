import 'package:flutter/foundation.dart';
import '../../models/user_model.dart';

class MockAuthService {
  // Singleton instance
  static final MockAuthService _instance = MockAuthService._internal();
  factory MockAuthService() => _instance;
  MockAuthService._internal();

  // Biến lưu trữ trạng thái đăng nhập toàn cục
  final ValueNotifier<UserModel?> currentUserNotifier = ValueNotifier<UserModel?>(null);

  UserModel? get currentUser => currentUserNotifier.value;

  // Giả lập Đăng nhập cứng
  Future<bool> login(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 500)); // Giả lập độ trễ mạng
    
    // Hardcode tài khoản: admin / 123456
    if (username == '079201001234' && password == '12345678') {
      currentUserNotifier.value = UserModel(
        uid: 'mock_uid_123',
        fullName: 'Nguyễn Văn A',
        email: 'nguyenvan@gmail.com',
        phone: '0123456789',
        cccd: '079201001234',
        bhxh: 'BHXH0000000',
        dateOfBirth: '01/01/1998',
        gender: 'Nam',
        bloodType: 'O',
        address: 'Hà Nội',
        emergencyContact: '0987654321',
      );
      return true;
    }
    return false;
  }

  // Giả lập Đăng xuất
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
    currentUserNotifier.value = null;
  }
}
