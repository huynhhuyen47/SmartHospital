import 'package:flutter/material.dart';
import 'package:smarthospital/features/notification/views/notification_screen.dart';
import '../../../app/routes.dart';
import '../../../models/user_model.dart';
import '../../../shared/theme/app_colors.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_item.dart';
import '../../auth/views/login_screen.dart'; // import login screen for logout
import '../../auth/controllers/auth_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileController _profileController = ProfileController();
  final AuthController _authController = AuthController();
  UserModel? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    setState(() => _isLoading = true);
    UserModel? user = await _profileController.getUserProfile();
    setState(() {
      _user = user;
      _isLoading = false;
    });
  }

  void _handleLogout() async {
    await _authController.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
          (route) => false,
    );
    // Get.offAll() => const LoginScreen();
    // Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: false,
        titleSpacing: NavigationToolbar.kMiddleSpacing,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.local_hospital,
                    color: AppColors.primary,
                    size: 32,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'SMART HOSPITAL',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                Text(
                  'THÔNG TIN TÀI KHOẢN',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: AppColors.primary),
            // onPressed: () {},
            onPressed: () => Navigator.pushNamed(context, AppRoutes.notification),
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner, color: AppColors.primary),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primaryDark))
            : _user == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Không tìm thấy thông tin người dùng'),
                        TextButton(
                          onPressed: _handleLogout,
                          child: const Text('Đăng xuất'),
                        )
                      ],
                    ),
                  )
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Thông tin tài khoản',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Tính năng chỉnh sửa đang được phát triển')),
                                );
                              },
                              icon: const Icon(Icons.edit, size: 16, color: AppColors.primary),
                              label: const Text(
                                'Chỉnh sửa',
                                style: TextStyle(color: AppColors.primary),
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor: AppColors.primaryLight,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ListView(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            children: [
                              ProfileItem(
                                icon: Icons.person_outline,
                                title: 'Họ và tên',
                                value: _user!.fullName?.toUpperCase() ?? 'Chưa cập nhật',
                              ),
                              ProfileItem(
                                icon: Icons.cake_outlined,
                                title: 'Ngày sinh',
                                value: _user!.dateOfBirth ?? 'Chưa cập nhật',
                              ),
                              ProfileItem(
                                icon: Icons.phone_outlined,
                                title: 'Số điện thoại',
                                value: _user!.phone ?? 'Chưa cập nhật',
                              ),
                              ProfileItem(
                                icon: Icons.email_outlined,
                                title: 'Email',
                                value: _user!.email ?? 'Chưa cập nhật email',
                              ),
                              ProfileItem(
                                icon: Icons.person,
                                title: 'Tên đăng nhập',
                                value: _user!.fullName ?? 'Chưa cập nhật',
                              ),
                              ProfileItem(
                                icon: Icons.transgender,
                                title: 'Giới tính',
                                value: _user!.gender ?? 'Chưa cập nhật',
                              ),
                              ProfileItem(
                                icon: Icons.badge_outlined,
                                title: 'Số CCCD/Hộ chiếu',
                                value: _user!.cccd ?? 'Chưa cập nhật',
                              ),
                              ProfileItem(
                                icon: Icons.verified_user_outlined,
                                title: 'Mã số BHXH',
                                value: _user!.bhxh ?? 'Chưa cập nhật',
                                showDivider: false, // Item cuối không có gạch dưới
                              ),
                              const SizedBox(height: 16),
                              // Nút đăng xuất
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton.icon(
                                    onPressed: _handleLogout,
                                    icon: const Icon(Icons.logout_rounded, color: Colors.white),
                                    label: const Text(
                                      'Đăng xuất', 
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                      elevation: 0,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
