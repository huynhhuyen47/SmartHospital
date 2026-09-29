import 'package:flutter/material.dart';
import '../../features/auth/views/login_screen.dart';
import 'main_navigation_shell.dart';
import '../../services/mock_auth_service.dart';
import '../../models/user_model.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserModel?>(
      valueListenable: MockAuthService().currentUserNotifier,
      builder: (context, user, child) {
        // Nếu người dùng đã đăng nhập (user != null), hiển thị ứng dụng chính.
        if (user != null) {
          return const MainNavigationShell();
        }
        
        // Nếu không, hiển thị màn hình đăng nhập.
        return const LoginScreen();
      },
    );
  }
}
