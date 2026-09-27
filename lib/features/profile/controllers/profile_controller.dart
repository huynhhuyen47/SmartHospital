import '../../../models/user_model.dart';
import '../../../services/firebase/auth_service.dart';
import '../../../services/firebase/firestore_service.dart';

class ProfileController {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  Future<UserModel?> getUserProfile() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final profile = await _firestoreService.getUserProfile(user.uid);
        if (profile != null) return profile;
      }
    } catch (_) {}

    // Dữ liệu người dùng mẫu cứng (không phụ thuộc database)
    return UserModel(
      uid: 'user_default_01',
      fullName: 'Nguyễn Văn A',
      phone: '0901234567',
      email: 'nguyenvana@gmail.com',
      cccd: '079201001234',
      bhxh: '792010012345',
      bloodType: 'O+',
      dateOfBirth: '01/01/2000',
      gender: 'Nam',
      address: '215 Hồng Bàng, Phường 11, Quận 5, TP.HCM',
      emergencyContact: '0987654321',
    );
  }
}
