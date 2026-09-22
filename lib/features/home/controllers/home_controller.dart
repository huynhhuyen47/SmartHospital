import 'package:flutter/material.dart';
import '../../../services/firebase/auth_service.dart';
import '../../../services/firebase/firestore_service.dart';

class HomeController extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  String userName = 'Khách';

  HomeController() {
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final user = _authService.currentUser;
    if (user != null) {
      final userProfile = await _firestoreService.getUserProfile(user.uid);
      if (userProfile != null) {
        userName = userProfile.fullName ?? 'Chưa cập nhật';
        notifyListeners();
      }
    }
  }

  int currentBannerIndex = 0;
  final PageController pageController = PageController();

  final List<Map<String, String>> newsList = [
    {
      'title': 'Trường Cao đẳng y tế Bạch Mai chào đón hơn 1.400 tân sinh vi...',
      'description': 'Trong hai ngày 9 và 10/9/2026, Trường Cao đẳng Y tế Bạch Mai tổ chức chươn...',
      'time': 'Hôm qua',
      'imageUrl': 'https://images.unsplash.com/photo-1527613426441-4da17471b66d?w=200&q=80',
    },
    {
      'title': 'Sốt cao kéo dài, đừng bỏ qua một tổn thương nhỏ trên da',
      'description': 'Với những cơn sốt cao, rét run, đau đầu, mệt mỏi chưa rõ nguyên nhân, một tổn...',
      'time': 'Hôm qua',
      'imageUrl': 'https://images.unsplash.com/photo-1584515979956-d9f6e5d09982?w=200&q=80',
    },
    {
      'title': 'Từ một trái tim được trao tặng đến hành trình làm chủ kỹ thuật...',
      'description': 'Từ quyết định đầy nhân văn của gia đình chàng trai trẻ không may dừng lại hàn...',
      'time': 'Hôm qua',
      'imageUrl': 'https://images.unsplash.com/photo-1579684385127-1ef15d508118?w=200&q=80',
    },
    {
      'title': 'Ung thư phổi không chỉ là câu chuyện của người hút thuốc',
      'description': 'Không hút thuốc không đồng nghĩa với không có nguy cơ ung thư phổi. Theo l...',
      'time': 'Hôm qua',
      'imageUrl': 'https://images.unsplash.com/photo-1505751172876-fa1923c5c528?w=200&q=80',
    },
    {
      'title': 'Sau mất mát và những lần IVF thất bại, người mẹ 43 tuổi vẫn ...',
      'description': 'Có những người bệnh bước ra khỏi...',
      'time': 'Hôm qua',
      'imageUrl': 'https://images.unsplash.com/photo-1516549655169-df83a0774514?w=200&q=80',
    },
  ];

  void onBannerChanged(int index) {
    currentBannerIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}