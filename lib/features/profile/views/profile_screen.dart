import 'package:flutter/material.dart';
import '../../../models/user_model.dart';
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
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE8F5E9),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.local_hospital, color: Color(0xFF1B8057), size: 30),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'BỆNH VIỆN BẠCH MAI',
                  style: TextStyle(
                    color: Color(0xFF1B8057),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'THÔNG TIN TÀI KHOẢN',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Color(0xFF1B8057)),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner, color: Color(0xFF1B8057)),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF1B8057)))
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
                                // Xử lý chỉnh sửa
                              },
                              icon: const Icon(Icons.edit, size: 16, color: Color(0xFF1B8057)),
                              label: const Text(
                                'Chỉnh sửa',
                                style: TextStyle(color: Color(0xFF1B8057)),
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor: const Color(0xFF1B8057).withOpacity(0.1),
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
                                value: _user!.dob ?? 'Chưa cập nhật',
                              ),
                              ProfileItem(
                                icon: Icons.phone_outlined,
                                title: 'Số điện thoại',
                                value: _user!.phoneNumber ?? 'Chưa cập nhật',
                              ),
                              ProfileItem(
                                icon: Icons.email_outlined,
                                title: 'Email',
                                value: _user!.email ?? 'Chưa cập nhật email',
                              ),
                              ProfileItem(
                                icon: Icons.person,
                                title: 'Tên đăng nhập',
                                value: _user!.username ?? 'Chưa cập nhật',
                              ),
                              ProfileItem(
                                icon: Icons.transgender,
                                title: 'Giới tính',
                                value: _user!.gender ?? 'Chưa cập nhật',
                              ),
                              ProfileItem(
                                icon: Icons.badge_outlined,
                                title: 'Số CCCD/Hộ chiếu',
                                value: _user!.idNumber ?? 'Chưa cập nhật',
                              ),
                              ProfileItem(
                                icon: Icons.verified_user_outlined,
                                title: 'Mã số BHXH',
                                value: _user!.healthInsuranceNumber ?? 'Chưa cập nhật',
                                showDivider: false, // Item cuối không có gạch dưới
                              ),
                              const SizedBox(height: 16),
                              // Nút đăng xuất tạm thời cho việc test
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                child: ElevatedButton(
                                  onPressed: _handleLogout,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                  ),
                                  child: const Text('Đăng xuất'),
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
