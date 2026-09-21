import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../features/auth/views/login_screen.dart';
import 'main_navigation_shell.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Hiển thị chỉ báo đang tải trong khi chờ sự kiện trạng thái xác thực đầu tiên.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        // Nếu người dùng đã đăng nhập, hiển thị ứng dụng chính.
        if (snapshot.hasData) {
          return const MainNavigationShell();
        }
        
        // Nếu không, hiển thị màn hình đăng nhập.
        return const LoginScreen();
      },
    );
  }
}
