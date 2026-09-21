import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;


final notificationService = NotificationService();

class NotificationService {
  // Doi tuong chinh de gui/huy thong bao
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // Cau hinh thong bao dung chung
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'nhac_lich_kham', // ID kenh
      'Nhac lich kham', // Ten hien thi trong cai dat dien thoai
      importance: Importance.high, // Do uu tien cao -> popup noi bat
      priority: Priority.high,    // Uu tien hien thi cao nhat
    ),
  );

  Future<void> initialize() async {
    // Cai dat mui gio Viet Nam
    tzdata.initializeTimeZones();// khoi tao va nap mui gio
    tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));

    // Khoi dong plugin voi icon mac dinh cua app
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        //thay doi logo o day
      ),
    );

    // Tao kenh thong bao uu tien cao
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'nhac_lich_kham',
            'Nhac lich kham',
            importance: Importance.high,
            playSound: true, // am thanh
            enableVibration: true, // rung
          ),
        );
  }

  // Dat lich nhac truoc gio kham 30 phut
  Future<void> scheduleAppointmentReminder({
    required int id,
    required String doctorName,
    required String department,
    required DateTime appointmentTime,
  }) async {
    // Tinh thoi diem can nhac = gio kham - 30 phut
    final thoiDiemNhac = appointmentTime.subtract(const Duration(minutes: 30));

    // Neu thoi diem nhac da qua roi thi khong lam gi
    if (thoiDiemNhac.isBefore(DateTime.now())) return;

    // Chuyen sang dinh dang co mui gio Viet Nam
    final thoiDiemNhacTZ = tz.TZDateTime.from(thoiDiemNhac, tz.local);

    // Len lich voi he thong Android
    // exactAllowWhileIdle: bao dung gio ke ca khi man hinh tat
    await _plugin.zonedSchedule(
      id: id,
      title: 'Nhac lich kham benh',
      body: 'Con 30 phut nua ban co lich kham voi $doctorName - Khoa $department',
      scheduledDate: thoiDiemNhacTZ,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // Hien thong bao ngay lap tuc (dung de test/demo)
  Future<void> showNow({
    required int id,
    String? title,
    String? body,
     String? doctorName,
     String? department,
  }) async {
    await _plugin.show(
      id: id,
      title: title ?? 'Đặt lịch khám thành công!',
      body: body ?? 'Bạn có lịch khám với $doctorName - Khoa $department',
      notificationDetails: _details,
    );
  }

  // Huy 1 thong bao theo ID
  Future<void> cancelReminder(int id) async {
    await _plugin.cancel(id: id);
  }

  // Huy tat ca thong bao
  Future<void> cancelAllReminders() async {
    await _plugin.cancelAll();
  }
}
