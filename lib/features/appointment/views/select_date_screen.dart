import 'package:flutter/material.dart';
import 'package:smarthospital/shared/theme/app_colors.dart';
import 'package:intl/intl.dart';
import '../../../app/routes.dart';
import '../controllers/appointment_controller.dart';
import '../widgets/booking_stepper.dart';
import 'select_time_screen.dart';

class SelectDateScreen extends StatefulWidget {
  const SelectDateScreen({super.key});

  @override
  State<SelectDateScreen> createState() => _SelectDateScreenState();
}

class _SelectDateScreenState extends State<SelectDateScreen> {
  // 1. Khai báo Controller là thuộc tính của State (không khởi tạo lại trong build)
  late final AppointmentController _controller;
  late final List<Map<String, String>> dates;

  @override
  void initState() {
    super.initState();
    _controller = AppointmentController();
    dates = _generateDates();
  }

  /// Hàm khởi tạo danh sách ngày linh hoạt theo ngày thực tế
  List<Map<String, String>> _generateDates({int daysCount = 7}) {
    final List<Map<String, String>> generatedList = [];
    final DateTime now = DateTime.now();

    for (int i = 0; i < daysCount; i++) {
      final DateTime currentDate = now.add(Duration(days: i));

      String dayOfWeek;
      if (i == 0) {
        dayOfWeek = 'Hôm nay';
      } else if (i == 1) {
        dayOfWeek = 'Ngày mai';
      } else {
        // Định dạng thứ: T2, T3, T4, T5, T6, T7, CN
        final int weekday = currentDate.weekday;
        dayOfWeek = (weekday == DateTime.sunday) ? 'CN' : 'T${weekday + 1}';
      }

      generatedList.add({
        'dayOfWeek': dayOfWeek,
        'date': DateFormat('d/M').format(currentDate),           // Ví dụ: 22/9
        'fullDate': DateFormat('dd/MM/yyyy').format(currentDate), // Ví dụ: 22/09/2026
      });
    }

    return generatedList;
  }

  /// Mở BottomSheet/Màn hình chọn giờ khám
  void _openSelectTimeBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SelectTimeScreen(),
    ).then((_) {
      // Refresh lại giao diện khi chọn xong giờ
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppointmentController();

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
              'Lịch khám',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // 1. BookingStepper dùng chung
          const BookingStepper(currentStep: 3),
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
                      Icon(Icons.calendar_month_outlined, color: AppColors.primary, size: 22),
                      SizedBox(width: 6),
                      Text(
                        'Chọn ngày và giờ khám',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Đọc Getter chuẩn từ Controller
                  Text('Bệnh nhân: ${controller.displayPatientName}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  Text('${controller.selectedMethod ?? 'Theo chuyên khoa'}: ${controller.displayDoctor != 'Chưa chọn bác sĩ' ? controller.displayDoctor : controller.displayDepartment}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 20),

                  const Text(
                    'Chọn ngày khám:',
                    style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 14),
                  ),
                  const SizedBox(height: 10),

                  // Sửa: Dùng SingleChildScrollView chiều ngang để vuốt 7 ngày không bị tràn màn hình (Overflow)
                  SizedBox(
                    height: 70,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: dates.length,
                      itemBuilder: (context, index) {
                        final item = dates[index];
                        final isSelected = _controller.selectedDate == item['fullDate'];

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _controller.selectedDate = item['fullDate'];
                              _controller.selectedTime = null;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 72,
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : Colors.grey.shade300,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item['dayOfWeek']!,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : Colors.grey[700],
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item['date']!,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: isSelected ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),

                  if (controller.selectedDate == null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 36),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            'Vui lòng chọn ngày khám',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                          ),
                        ],
                      ),
                    ),

                  if (controller.selectedDate != null) ...[
                    const Text(
                      'Giờ khám:',
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 14),
                    ),
                    const SizedBox(height: 10),
                    if (controller.selectedTime != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time_filled, color: AppColors.primary, size: 24),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    controller.displayTime,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                                  ),
                                  Text(
                                    'Ngày: ${controller.displayDate}',
                                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.check_circle, color: AppColors.primary, size: 24),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: OutlinedButton.icon(
                          onPressed: _openSelectTimeBottomSheet,
                          icon: const Icon(Icons.edit, size: 16, color: Colors.grey),
                          label: const Text('Đổi giờ khám', style: TextStyle(color: Colors.grey)),
                        ),
                      ),
                    ] else ...[
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                          onPressed: _openSelectTimeBottomSheet,
                          icon: const Icon(Icons.access_time, color: Colors.white),
                          label: const Text('Chọn giờ khám', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),

          // 3. Thanh nút bấm chuyển bước
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Quay lại', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (controller.selectedDate != null && controller.selectedTime != null)
                          ? AppColors.primary
                          : Colors.grey.shade300,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: (controller.selectedDate != null && controller.selectedTime != null)
                        ? () {
                      controller.setDateTime(
                        date: controller.selectedDate!,
                        time: controller.selectedTime!,
                        clinicRoom: controller.selectedClinicRoom,
                      );
                      Navigator.pushNamed(context, AppRoutes.appointmentConfirmation);
                    }
                        : null,
                    child: Text(
                      'Tiếp tục',
                      style: TextStyle(
                        color: (controller.selectedDate != null && controller.selectedTime != null)
                            ? Colors.white
                            : Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}