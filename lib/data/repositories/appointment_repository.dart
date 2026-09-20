import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';

/// Singleton ChangeNotifier — nguồn sự thật duy nhất cho danh sách lịch hẹn.
/// Tất cả màn hình đọc/ghi lịch hẹn đều phải thông qua class này.
class AppointmentRepository extends ChangeNotifier {
  // ── Singleton ──────────────────────────────────────────────────────────────
  static final AppointmentRepository _instance = AppointmentRepository._internal();

  factory AppointmentRepository() => _instance;

  AppointmentRepository._internal();

  // ── State ──────────────────────────────────────────────────────────────────
  final List<AppointmentModel> _appointments = [];

  /// Danh sách lịch hẹn (read-only từ bên ngoài).
  List<AppointmentModel> get appointments => List.unmodifiable(_appointments);

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Thêm lịch hẹn mới (gọi sau khi thanh toán thành công).
  void addAppointment(AppointmentModel appointment) {
    final index = _appointments.indexWhere(
          (a) => a.appointmentId == appointment.appointmentId,
    );
    if (index == -1) {
      _appointments.insert(0, appointment); // Mới nhất lên đầu
    } else {
      _appointments[index] = appointment;
    }
    notifyListeners();
  }

  /// Tra cứu lịch hẹn theo ID. Trả về null nếu không tìm thấy.
  AppointmentModel? getById(String appointmentId) {
    try {
      return _appointments.firstWhere(
        (a) => a.appointmentId == appointmentId,
      );
    } catch (_) {
      return null;
    }
  }

  /// Hủy lịch hẹn: cập nhật status → "Đã hủy" và notify tất cả listener.
  Future<bool> cancelAppointment(String appointmentId) async {
    final index = _appointments.indexWhere(
      (a) => a.appointmentId == appointmentId,
    );
    if (index == -1) return false;

    // TODO: Thay bằng Firestore update thực tế
    // await FirebaseFirestore.instance
    //     .collection('appointments')
    //     .doc(appointmentId)
    //     .update({'status': 'Đã hủy'});
    await Future.delayed(const Duration(seconds: 2));

    final old = _appointments[index];
    _appointments[index] = AppointmentModel(
      appointmentId: old.appointmentId,
      treatmentCode: old.treatmentCode,
      patientId: old.patientId,
      patientName: old.patientName,
      doctorId: old.doctorId,
      doctorName: old.doctorName,
      department: old.department,
      dateTime: old.dateTime,
      fee: old.fee,
      status: 'Đã hủy',
      symptoms: old.symptoms,
      hospital: old.hospital,
      clinicRoom: old.clinicRoom,
    );

    notifyListeners();
    return true;
  }
}


