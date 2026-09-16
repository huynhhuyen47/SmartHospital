import 'package:flutter/material.dart';
import '../../../models/appointment_model.dart';

class AppointmentTicketController extends ChangeNotifier {
  AppointmentModel? appointment;
  bool isCancelling = false;
  bool isCancelled = false;

  void initData(AppointmentModel? data) {
    if (appointment == null && !isCancelled) {
      appointment = data ?? AppointmentModel(
        appointmentId: 'AP51620260919-000002',
        treatmentCode: '000007224943',
        patientId: 'UID123',
        patientName: 'Nguyễn Ngọc Phương Uyên',
        doctorId: 'DOC123',
        doctorName: 'LÊ VĂN HIỆP',
        department: 'Tiêu Hóa',
        dateTime: DateTime(2026, 9, 19, 6, 15),
        fee: 300000,
        status: 'Đã xác nhận',
        symptoms: 'tgg',
      );
    }
  }

  // 2. Logic xử lý hủy lịch (Control)
  Future<bool> cancelAppointment() async {
    isCancelling = true;
    notifyListeners(); // Báo cho View cập nhật giao diện thành Loading

    try {
      // TODO: Thay thế bằng lệnh update Firestore thực tế
      // await FirebaseFirestore.instance.collection('appointments').doc(appointment!.appointmentId).update({'status': 'Đã hủy'});

      // Giả lập độ trễ mạng
      await Future.delayed(const Duration(seconds: 2));

      isCancelling = false;
      isCancelled = true;
      appointment = null; // Lịch hẹn biến mất khỏi màn hình
      notifyListeners();
      return true; // Trả về true báo hiệu hủy thành công

    } catch (e) {
      isCancelling = false;
      notifyListeners();
      return false; // Trả về false nếu lỗi mạng/database
    }
  }
}