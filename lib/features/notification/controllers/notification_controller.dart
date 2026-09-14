import 'package:smarthospital/services/notifications/notification_service.dart';

class NotificationController {

  Future<void> scheduleReminder({
    required int id,
    required String doctorName,
    required String department,
    required DateTime appointmentTime,
  }) async {
    await notificationService.scheduleAppointmentReminder(
      id: id,
      doctorName: doctorName,
      department: department,
      appointmentTime: appointmentTime,
    );
  }

  Future<void> cancelReminder(int id) async {
    await notificationService.cancelReminder(id);
  }

  Future<void> cancelAll() async {
    await notificationService.cancelAllReminders();
  }
}
