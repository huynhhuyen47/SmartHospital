import '../../../models/user_model.dart';
import '../../../services/firebase/auth_service.dart';
import '../../../services/firebase/firestore_service.dart';

class ProfileController {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  Future<UserModel?> getUserProfile() async {
    final user = _authService.currentUser;
    if (user != null) {
      return await _firestoreService.getUserProfile(user.uid);
    }
    return null;
  }
}
