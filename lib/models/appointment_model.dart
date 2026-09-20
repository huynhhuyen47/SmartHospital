import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentModel {
  final String appointmentId;
  final String treatmentCode; // mã barcode
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final String department;
  final DateTime dateTime;
  final double fee;
  final String status;
  final String symptoms; // triệu chứng
  final String hospital;
  final String clinicRoom;

  AppointmentModel({
    required this.appointmentId,
    required this.treatmentCode,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.department,
    required this.dateTime,
    required this.fee,
    required this.status,
    required this.symptoms,
    this.hospital = '',
    this.clinicRoom = '',
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      appointmentId: json['appointmentId'] ?? '',
      treatmentCode: json['treatmentCode'] ?? '',
      patientId: json['patientId'] ?? '',
      patientName: json['patientName'] ?? '',
      doctorId: json['doctorId'] ?? '',
      doctorName: json['doctorName'] ?? '',
      department: json['department'] ?? '',
      // Xử lý chuyển đổi Timestamp từ Firebase
      dateTime: json['dateTime'] != null
          ? (json['dateTime'] as Timestamp).toDate()
          : DateTime.now(),
      fee: (json['fee'] ?? 0).toDouble(),
      status: json['status'] ?? 'Chờ xác nhận',
      symptoms: json['symptoms'] ?? '',
      hospital: json['hospital'] ?? '',
      clinicRoom: json['clinicRoom'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'appointmentId': appointmentId,
      'treatmentCode': treatmentCode,
      'patientId': patientId,
      'patientName': patientName,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'department': department,
      'dateTime': dateTime,
      'fee': fee,
      'status': status,
      'symptoms': symptoms,
      'hospital': hospital,
      'clinicRoom': clinicRoom,
    };
  }
}