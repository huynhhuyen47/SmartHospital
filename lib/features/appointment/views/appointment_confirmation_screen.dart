import 'package:flutter/material.dart';
import '../../../app/routes.dart';
import '../../../shared/theme/app_colors.dart';
import '../controllers/appointment_controller.dart';
import '../widgets/booking_stepper.dart';
import '../widgets/appointment_summary.dart';
import 'package:smarthospital/services/notifications/notification_service.dart';

class AppointmentConfirmationScreen extends StatefulWidget {
  const AppointmentConfirmationScreen({super.key});

  @override
  State<AppointmentConfirmationScreen> createState() =>
      _AppointmentConfirmationScreenState();
}

class _AppointmentConfirmationScreenState
    extends State<AppointmentConfirmationScreen> {
  final TextEditingController _symptomController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _symptomController.text = AppointmentController().symptom;

    _symptomController.addListener(() {
      AppointmentController().setSymptom(_symptomController.text);
      setState(() {});
    });
  }
  @override
  void dispose() {
    _symptomController.dispose();
    super.dispose();
  }

  // Pop-up BottomSheet tóm tắt xác nhận trước khi hoàn tất (Lấy động 100% từ Controller)
  void _showFinalConfirmationBottomSheet() {
    final controller = AppointmentController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Xác nhận đặt lịch',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(modalContext),
                  ),
                ],
              ),
              const Text(
                'Vui lòng kiểm tra thông tin đặt lịch:',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 16),

              // Đọc thông tin trực tiếp từ Controller
              _buildPopupRow(
                Icons.person_outline,
                'Họ tên:',
                controller.patientName.isNotEmpty
                    ? controller.patientName
                    : 'Chưa chọn',
              ),
              _buildPopupRow(
                Icons.medical_services_outlined,
                'Chuyên khoa:',
                controller.selectedDepartment ?? 'Chưa chọn',
              ),
              if (controller.selectedDoctor != null &&
                  controller.selectedDoctor!.isNotEmpty)
                _buildPopupRow(
                  Icons.badge_outlined,
                  'Bác sĩ:',
                  controller.selectedDoctor!,
                ),
              _buildPopupRow(
                Icons.calendar_today_outlined,
                'Ngày khám:',
                controller.selectedDate ?? 'Chưa chọn',
              ),
              _buildPopupRow(
                Icons.access_time,
                'Giờ khám:',
                controller.selectedTime ?? 'Chưa chọn',
              ),
              _buildPopupRow(
                Icons.meeting_room_outlined,
                'Phòng khám:',
                controller.selectedClinicRoom ?? 'Chưa phân phòng',
              ),
              _buildPopupRow(
                Icons.note_alt_outlined,
                'Triệu chứng:',
                controller.displaySymptom,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: const [
                    Icon(
                        Icons.info_outline, color: AppColors.primary, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Sau khi đặt lịch thành công, bạn sẽ nhận được thông báo xác nhận.',
                        style: TextStyle(color: AppColors.primary,
                            fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.pop(modalContext),
                      child: const Text(
                        'Hủy',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        try {
                          await notificationService.showNow(
                            id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                            title: 'Đặt lịch khám thành công!',
                            body: 'Bác sĩ: ${controller.displayDoctor} - ${controller.displayDepartment} (${controller.displayTime} ngày ${controller.displayDate})',
                          );
                        } catch (e) {
                          debugPrint('Lỗi thông báo: $e');
                        }

                        if (!context.mounted) return;
                        Navigator.pop(modalContext);
                        Navigator.pushNamed(context, AppRoutes.payment);
                      },
                      child: const Text(
                        'Xác nhận đặt lịch',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPopupRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF8),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.local_hospital, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text(
              'Xác nhận',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. BookingStepper dùng chung
          const BookingStepper(currentStep: 4),
          const Divider(height: 1),

          // 2. Nội dung chính
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.check_box, color: AppColors.primary, size: 22),
                      SizedBox(width: 6),
                      Text(
                        'Xác nhận thông tin đặt lịch',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Vui lòng kiểm tra thông tin và nhập triệu chứng',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 16),

                  // Ô nhập triệu chứng
                  Row(
                    children: const [
                      Text('📝 ', style: TextStyle(fontSize: 14)),
                      Text(
                        'Triệu chứng/Lý do khám:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                            fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _symptomController,
                          maxLength: 500,
                          maxLines: 4,

                          onChanged: (value) {
                            AppointmentController().setSymptom(value);
                          },
                          buildCounter: (context,
                              {required currentLength,
                                required isFocused,
                                maxLength}) =>
                          null,
                          decoration: const InputDecoration(
                            hintText: 'Mô tả triệu chứng, tình trạng sức khỏe...',
                            hintStyle:
                            TextStyle(color: Colors.grey, fontSize: 14),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(12),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 12, bottom: 8),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${_symptomController.text.length}/500',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Khung THÔNG TIN ĐẶT LỊCH
                   AppointmentSummary(),
                  const SizedBox(height: 20),

                  // Lưu ý quan trọng
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.info_outline,
                                color: Colors.orange, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'LƯU Ý QUAN TRỌNG',
                              style: TextStyle(
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildBulletNote(
                            'Vui lòng có mặt trước 15 phút so với giờ hẹn'),
                        _buildBulletNote(
                            'Mang theo CCCD/Hộ chiếu và thẻ BHYT (nếu có)'),
                        _buildBulletNote('Có thể hủy lịch trước 2 tiếng'),
                        _buildBulletNote(
                            'Liên hệ hotline nếu cần thay đổi: 1900 888 866'),
                        _buildBulletNote('Tuân thủ quy định của bệnh viện'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Thanh nút bấm phía dưới
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Quay lại',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _showFinalConfirmationBottomSheet,
                    child: const Text('Xác nhận đặt lịch',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletNote(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ',
              style: TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                  fontSize: 14)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.amber.shade900, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}