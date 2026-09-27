import 'package:flutter/material.dart';

import '../../../data/repositories/appointment_repository.dart';
import '../../../models/appointment_model.dart';

class AppointmentTicketController extends ChangeNotifier {
  final _repo = AppointmentRepository();

  bool isCancelling = false;

  bool get isCancelled {
    if (_appointmentId == null) return false;
    final apt = _repo.getById(_appointmentId!);
    return apt?.status == 'Đã hủy';
  }

  String? _appointmentId;

  /// Lấy lịch hẹn trực tiếp từ Repository (luôn mới nhất).
  AppointmentModel? get appointment =>
      _appointmentId != null ? _repo.getById(_appointmentId!) : null;

  void initData(AppointmentModel? data) {
    if (data != null) {
      _appointmentId = data.appointmentId;
      // Đảm bảo appointment này tồn tại trong repo
      if (_repo.getById(data.appointmentId) == null) {
        _repo.addAppointment(data);
      }
    } else if (_appointmentId == null) {
      // Lấy lịch hẹn MỚI NHẤT từ repo (index 0 vì addAppointment insert vào đầu)
      final list = _repo.appointments;
      if (list.isNotEmpty) {
        _appointmentId = list.first.appointmentId;
      }
    }
    // Lắng nghe repo để rebuild UI khi repo thay đổi (hủy lịch từ màn hình khác)
    _repo.removeListener(_onRepoChanged); // tránh đăng ký trùng
    _repo.addListener(_onRepoChanged);
  }

  void _onRepoChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _repo.removeListener(_onRepoChanged);
    super.dispose();
  }

  /// Hủy lịch hẹn — delegate xuống Repository.
  Future<bool> cancelAppointment() async {
    if (_appointmentId == null) return false;

    isCancelling = true;
    notifyListeners();

    try {
      final success = await _repo.cancelAppointment(_appointmentId!);
      isCancelling = false;
      notifyListeners();
      return success;
    } catch (e) {
      isCancelling = false;
      notifyListeners();
      return false;
    }
  }
}
