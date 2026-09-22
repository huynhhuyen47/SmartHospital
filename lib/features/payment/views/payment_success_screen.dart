import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../models/appointment_model.dart';
import '../../../shared/theme/app_colors.dart';

class PaymentSuccessScreen extends StatefulWidget {
  const PaymentSuccessScreen({super.key});

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> {
  AppointmentModel? _appointment;
  bool _added = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_added) {
      _added = true;
      _appointment =
          ModalRoute.of(context)?.settings.arguments as AppointmentModel?;
      // Lưu lịch hẹn mới vào repo — chỉ chạy đúng 1 lần
      if (_appointment != null) {
        AppointmentRepository().addAppointment(_appointment!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appointment =
        _appointment ??
        (ModalRoute.of(context)?.settings.arguments as AppointmentModel?);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: AppColors.primary,
                  size: 80,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Thanh Toán Thành Công!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Giao dịch viện phí của bạn đã được ghi nhận thành công trên hệ thống SmartHospital.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 32),
              if (appointment != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      _buildRow('Mã đặt lịch:', appointment.appointmentId),
                      _buildRow('Bệnh nhân:', appointment.patientName),
                      _buildRow('Chuyên khoa:', appointment.department),
                      _buildRow('Trạng thái:', 'Đã thanh toán (VietQR)'),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.appointmentTicket,
                      arguments: appointment,
                    );
                  },
                  icon: const Icon(Icons.qr_code, color: Colors.white),
                  label: const Text(
                    'Xem Vé Khám Điện Tử',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // TextButton(
              //   onPressed: () {
              //     Navigator.pushNamedAndRemoveUntil(
              //       context,
              //       AppRoutes.home,
              //       (route) => false,
              //     );
              //   },

              // child: const Text(
              //   'Về Trang Chủ',
              //   style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold),
              // ),
              TextButton(
                onPressed: () {
                  // Xóa tất cả màn hình đặt lịch/thanh toán và quay về Shell ban đầu
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: const Text(
                  'Về Trang Chủ',
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
