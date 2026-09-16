import 'package:flutter/material.dart';
import 'package:smarthospital/features/notification/controllers/notification_controller.dart';
import 'package:smarthospital/services/notifications/notification_service.dart';
import 'package:smarthospital/shared/theme/app_colors.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationController _controller = NotificationController();

  @override
  void initState() {
    super.initState();
    // Khoi tao kenh thong bao ngay khi mo man hinh
    notificationService.initialize();
  }

  // Danh sach lich kham mau de test
  final List<Map<String, dynamic>> _appointments = [
    {
      'id': 1,
      'doctorName': 'BS. Nguyen Van A',
      'department': 'Noi khoa',
      'time': DateTime.now().add(const Duration(minutes: 3)),
      'scheduled': false,
    },
    {
      'id': 2,
      'doctorName': 'BS. Tran Thi B',
      'department': 'Nhi khoa',
      'time': DateTime.now().add(const Duration(minutes: 5)),
      'scheduled': false,
    },
    {
      'id': 3,
      'doctorName': 'BS. Le Van C',
      'department': 'Tim mach',
      'time': DateTime.now().add(const Duration(minutes: 10)),
      'scheduled': false,
    },
  ];

  // Ham phu hien thanh thong bao nhanh o duoi man hinh
  void _hienThongBao(String noiDung, Color mau) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(noiDung), backgroundColor: mau));
  }

  // 1. Dat nhac truoc gio kham
  Future<void> _scheduleReminder(int index) async {
    final appt = _appointments[index];
    await _controller.scheduleReminder(
      id: appt['id'],
      doctorName: appt['doctorName'],
      department: appt['department'],
      appointmentTime: appt['time'],
    );
    setState(() => _appointments[index]['scheduled'] = true);
    _hienThongBao('Da dat lich nhac truoc 30 phut', AppColors.primary);
  }

  // 2. Huy nhac lich kham
  Future<void> _cancelReminder(int index) async {
    final appt = _appointments[index];
    await _controller.cancelReminder(appt['id']);
    setState(() => _appointments[index]['scheduled'] = false);
    _hienThongBao('Da huy lich nhac', AppColors.danger);
  }

  // 3. Test ban thong bao ngay lap tuc
  Future<void> _testNow(int index) async {
    final appt = _appointments[index];
    await notificationService.showNow(
      id: appt['id'] + 100, // Tranh trung ID
      doctorName: appt['doctorName'],
      department: appt['department'],
    );
    _hienThongBao('Thong bao hien ngay!', AppColors.accent);
  }

  // Format thoi gian: Gio:Phut - Ngay/Thang/Nam
  String _formatTime(DateTime time) {
    String gio = time.hour.toString().padLeft(2, '0');
    String phut = time.minute.toString().padLeft(2, '0');
    return '$gio:$phut - ${time.day}/${time.month}/${time.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nhac lich kham'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _appointments.isEmpty
          ? const Center(child: Text('Khong co lich kham!'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _appointments.length,
              itemBuilder: (context, index) {
                final appt = _appointments[index];
                final bool isScheduled = appt['scheduled'];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hang 1: Icon benh vien + Ten bac si + Icon chuong
                        Row(
                          children: [
                            const Icon(Icons.local_hospital, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                appt['doctorName'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (isScheduled)
                              const Icon(Icons.notifications_active,
                                  color: AppColors.primary, size: 20),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Hang 2: Khoa
                        Text('Khoa: ${appt['department']}'),
                        const SizedBox(height: 4),

                        // Hang 3: Gio kham
                        Text('Gio kham: ${_formatTime(appt['time'])}'),
                        const SizedBox(height: 12),

                        // Hang 4: 2 nut bam
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _testNow(index),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.accent,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text('Test ngay'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => isScheduled
                                    ? _cancelReminder(index)
                                    : _scheduleReminder(index),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      isScheduled ? AppColors.danger : AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(isScheduled ? 'Huy nhac' : 'Dat nhac'),
                              ),
                            ),
                          ],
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
