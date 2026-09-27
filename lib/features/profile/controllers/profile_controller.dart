import '../../../models/user_model.dart';
import '../../../services/mock_auth_service.dart';

class ProfileController {
  final MockAuthService _mockAuthService = MockAuthService();

  Future<UserModel?> getUserProfile() async {
    // Lấy thông tin từ MockAuthService (RAM) thay vì gọi Firestore
    return _mockAuthService.currentUser;
  }
}
