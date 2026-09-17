import 'package:flutter/material.dart';

class AppointmentController extends ChangeNotifier {
  static final AppointmentController _instance =
      AppointmentController._internal();

  factory AppointmentController() => _instance;

  AppointmentController._internal();

  // State
  String symptom = '';
  String patientName = 'Nguyễn Văn A';
  String? selectedHospital;
  String? selectedMethod;
  String? selectedDepartment;
  String? selectedDoctor;
  String? selectedClinicRoom;
  String? selectedDate;
  String? selectedTime;
  String estimatedFee = '300,000 VNĐ';

  // --- GETTERS DÀNH CHO VIEW (View chỉ việc gọi hiển thị, không if/else) ---
  String get displayPatientName =>
      patientName.isNotEmpty ? patientName : 'Chưa chọn bệnh nhân';
  String get displayDepartment => selectedDepartment ?? 'Chưa chọn chuyên khoa';
  String get displayDoctor => selectedDoctor ?? 'Chưa chọn bác sĩ';
  String get displayClinicRoom => selectedClinicRoom ?? 'Chưa phân phòng';
  String get displayDate => selectedDate ?? 'Chưa chọn ngày';
  String get displayTime => selectedTime ?? 'Chưa chọn giờ';
  String get displaySymptom => symptom.trim().isNotEmpty ? symptom : 'Không có';

  // --- LOGIC ĐIỀU PHỐI (Controller quyết định khi nào được đi tiếp) ---
  bool get canProceed {
    if (selectedHospital == null || selectedMethod == null) return false;
    if (selectedMethod == 'department' && selectedDepartment != null)
      return true;
    if (selectedMethod == 'doctor' && selectedDoctor != null) return true;
    return false;
  }
  void setSymptom(String value) {
    symptom = value;
    notifyListeners();
  }
  // --- ACTIONS ---
  void setMethodInfo({
    required String hospital,
    required String method,
    String? department,
    String? doctor,
    String? clinicRoom,
    required String fee,
  }) {
    selectedHospital = hospital;
    selectedMethod = method;
    selectedDepartment = department;
    selectedDoctor = doctor;
    selectedClinicRoom = clinicRoom;
    notifyListeners();
  }

  // Cập nhật Bước 1: Chọn bệnh nhân
  void setPatient(String name) {
    patientName = name;
    notifyListeners();
  }

  void setHospital(String hospital) {
    selectedHospital = hospital;
    notifyListeners();
  }
  // Cập nhật Bước 3: Chọn ngày & giờ khám
  void setDateTime({
    required String date,
    required String time,
    String? clinicRoom,
  }) {
    selectedDate = date;
    selectedTime = time;
    // Chỉ cập nhật phòng khám mới nếu clinicRoom có giá trị, nếu null thì giữ nguyên phòng khám đã lưu từ Bước 2
    if (clinicRoom != null && clinicRoom.isNotEmpty) {
      selectedClinicRoom = clinicRoom;
    }
    notifyListeners();
  }

  // Reset dữ liệu về ban đầu khi bắt đầu lượt đặt mới
  void resetBooking() {
    patientName = '';
    selectedHospital = null;
    selectedMethod = null;
    selectedDepartment = null;
    selectedDoctor = null;
    selectedClinicRoom = null;
    selectedDate = null;
    selectedTime = null;
    estimatedFee = '300,000 VNĐ';
    notifyListeners();
  }

  void resetAfterStep2() {
    selectedDate = null;
    selectedTime = null;
    notifyListeners();
  }
}
