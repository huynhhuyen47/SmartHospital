import 'package:flutter/material.dart';
import 'package:smarthospital/data/repositories/appointment_repository.dart';
import 'package:smarthospital/models/appointment_model.dart';
import 'package:smarthospital/services/notifications/notification_service.dart';
import 'package:smarthospital/shared/theme/app_colors.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    // Khoi tao kenh thong bao ngay khi mo man hinh
    notificationService.initialize();
  }

  // Ham hien thong bao nhanh o duoi man hinh
  void _hienThongBao(String noiDung, Color mau) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(noiDung), backgroundColor: mau),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Lay danh sach cac lich kham thuc te da dat tu AppointmentRepository
    final List<AppointmentModel> bookedAppointments =
        AppointmentRepository().appointments;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Nhắc lịch khám bệnh'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: bookedAppointments.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Chưa có lịch khám nào được đặt!',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Sau khi bạn hoàn tất đặt lịch khám thành công, các lịch hẹn sẽ xuất hiện tại đây để bạn có thể bật thông báo nhắc nhở.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: bookedAppointments.length,
              itemBuilder: (context, index) {
                final appt = bookedAppointments[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.local_hospital,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    appt.doctorName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    appt.department,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.notifications_active,
                              color: AppColors.primary,
                              size: 22,
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 15,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Thời gian khám: ${appt.dateTime.toString().contains('.') ? appt.dateTime.toString().split('.').first : appt.dateTime.toString()}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline,
                              size: 15,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Bệnh nhân: ${appt.patientName}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              await notificationService.showNow(
                                id: index + 100,
                                title: 'Nhắc lịch khám bệnh 🏥',
                                body:
                                    'Bạn có lịch hẹn với ${appt.doctorName} (${appt.department}) lúc ${appt.dateTime}',
                              );
                              _hienThongBao(
                                'Đã đưa ra thông báo nhắc nhở!',
                                AppColors.primary,
                              );
                            },
                            icon: const Icon(
                              Icons.notifications_active,
                              size: 18,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Đưa ra thông báo nhắc nhở',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
