import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _dobController = TextEditingController();
  final _cccdController = TextEditingController();
  final _phoneController = TextEditingController();
  final AuthController _authController = AuthController();
  
  bool _isLoading = false;

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      // Default password for simplicity in this demo based on UI
      // In a real app, there should be a password field in registration
      String defaultPassword = 'Password123@'; 
      
      bool success = await _authController.register(
        fullName: _fullNameController.text.trim(),
        dob: _dobController.text.trim(),
        cccd: _cccdController.text.trim(),
        phone: _phoneController.text.trim(),
        password: defaultPassword,
        context: context,
      );
      
      setState(() => _isLoading = false);
      
      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đăng ký thành công! Hãy đăng nhập.')),
        );
        Navigator.of(context).pop(); // Quay lại trang đăng nhập
      }
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _dobController.dispose();
    _cccdController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'BỆNH VIỆN BẠCH MAI',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B8057),
                ),
                textAlign: TextAlign.center,
              ),
              const Text(
                'BACH MAI HOSPITAL',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'ĐĂNG KÝ TÀI KHOẢN',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 24),
              
              // Form box
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      AuthTextField(
                        controller: _fullNameController,
                        hintText: 'Họ và tên',
                        prefixIcon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Vui lòng nhập họ tên';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      AuthTextField(
                        controller: _dobController,
                        hintText: 'Ngày sinh (dd/MM/yyyy)',
                        prefixIcon: Icons.cake_outlined,
                        keyboardType: TextInputType.datetime,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Vui lòng nhập ngày sinh';
                          return null;
                        },
                      ),
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: EdgeInsets.only(top: 4.0, right: 8.0),
                          child: Text('0/10', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      AuthTextField(
                        controller: _cccdController,
                        hintText: 'Số CCCD/Hộ chiếu',
                        prefixIcon: Icons.badge_outlined,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Vui lòng nhập CCCD';
                          return null;
                        },
                      ),
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: EdgeInsets.only(top: 4.0, right: 8.0),
                          child: Text('0/20', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      AuthTextField(
                        controller: _phoneController,
                        hintText: 'Số điện thoại',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Vui lòng nhập số điện thoại';
                          return null;
                        },
                      ),
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: EdgeInsets.only(top: 4.0, right: 8.0),
                          child: Text('0/10', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Nút quét QR
                      Container(
                        width: double.infinity,
                        height: 50,
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFF1B8057)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.qr_code_scanner, color: Color(0xFF1B8057)),
                          label: const Text(
                            'Quét QR CCCD/phiếu khám',
                            style: TextStyle(color: Color(0xFF1B8057), fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B8057),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  'Tiếp tục',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text(
                  'Bạn đã có tài khoản? Đăng nhập ngay',
                  style: TextStyle(color: Color(0xFF1B8057), fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
