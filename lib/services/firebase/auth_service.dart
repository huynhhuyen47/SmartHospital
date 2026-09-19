import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Sign up
  Future<UserCredential?> signUpWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Lỗi đăng ký: $e');
    }
  }

  // Sign in
  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Lỗi đăng nhập: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Handle errors
  Exception _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential': //
        return Exception('Thông tin đăng nhập không chính xác.');
      case 'user-not-found':
        return Exception('Không tìm thấy người dùng.');
      case 'wrong-password':
        return Exception('Sai mật khẩu.');
      case 'email-already-in-use':
        return Exception('Email này đã được sử dụng.');
      case 'weak-password':
        return Exception('Mật khẩu quá yếu.');
      case 'invalid-email':
        return Exception('Email không hợp lệ.');
      default:
        return Exception(e.message ?? 'Đã xảy ra lỗi.');
    }
  }
}
