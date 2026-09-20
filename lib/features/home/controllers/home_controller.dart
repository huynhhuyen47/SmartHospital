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

  final List<Map<String, String>> banners = [
    {
      'title': 'Tư vấn y tế trực tuyến',
      'subtitle': 'Đặt lịch với bác sĩ chuyên khoa, hỗ trợ 24/7',
      'imageUrl': 'assets/images/banner1.png',
    },
    {
      'title': 'Khám sức khỏe định kỳ',
      'subtitle': 'Đặt lịch khám tổng quát - Ưu đãi đặc biệt',
      'imageUrl': 'assets/images/banner2.png',
    },
  ];

  final List<Map<String, String>> newsList = [
    {
      'title': 'Trường Cao đẳng y tế Bạch Mai chào đón hơn 1.400 tân sinh vi...',
      'description': 'Trong hai ngày 9 và 10/9/2026, Trường Cao đẳng Y tế Bạch Mai tổ chức chươn...',
      'time': 'Hôm qua',
      'imageUrl': 'https://via.placeholder.com/150',
    },
    {
      'title': 'Sốt cao kéo dài, đừng bỏ qua một tổn thương nhỏ trên da',
      'description': 'Với những cơn sốt cao, rét run, đau đầu, mệt mỏi chưa rõ nguyên nhân, một tổn...',
      'time': 'Hôm qua',
      'imageUrl': 'https://via.placeholder.com/150',
    },
    {
      'title': 'Từ một trái tim được trao tặng đến hành trình làm chủ kỹ thuật...',
      'description': 'Từ quyết định đầy nhân văn của gia đình chàng trai trẻ không may dừng lại hàn...',
      'time': 'Hôm qua',
      'imageUrl': 'https://via.placeholder.com/150',
    },
    {
      'title': 'Ung thư phổi không chỉ là câu chuyện của người hút thuốc',
      'description': 'Không hút thuốc không đồng nghĩa với không có nguy cơ ung thư phổi. Theo l...',
      'time': 'Hôm qua',
      'imageUrl': 'https://via.placeholder.com/150',
    },
    {
      'title': 'Sau mất mát và những lần IVF thất bại, người mẹ 43 tuổi vẫn ...',
      'description': 'Có những người bệnh bước ra khỏi...',
      'time': 'Hôm qua',
      'imageUrl': 'https://via.placeholder.com/150',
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