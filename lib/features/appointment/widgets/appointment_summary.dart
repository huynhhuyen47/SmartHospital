import 'package:flutter/material.dart';
import 'package:smarthospital/shared/theme/app_colors.dart';
import '../controllers/appointment_controller.dart';

class AppointmentSummary extends StatelessWidget {
  final String? patientName;
  final String? hospitalName;
  final String? method;
  final String? department;
  final String? doctorName;
  final String? appointmentDate;
  final String? appointmentTime;
  final String? clinicRoom;
  final String? symptom;
  final String? estimatedFee;

  const AppointmentSummary({
    super.key,
    this.patientName,
    this.hospitalName,
    this.method,
    this.department,
    this.doctorName,
    this.appointmentDate,
    this.appointmentTime,
    this.clinicRoom,
    this.symptom,
    this.estimatedFee,
  });

  @override
  Widget build(BuildContext context) {
    // Lấy instance controller dùng chung
    final controller = AppointmentController();

    // Ưu tiên truyền từ bên ngoài, nếu không có thì đọc từ Controller
    final String displayPatient = patientName ?? controller.patientName;
    final String displayHospital = hospitalName ?? (controller.selectedHospital ?? 'Chưa chọn');
    final String displayMethod = method ?? (controller.selectedMethod ?? 'Theo chuyên khoa');
    final String displayDepartment = department ?? (controller.selectedDepartment ?? 'Chưa chọn');
    final String? displayDoctor = doctorName ?? controller.selectedDoctor;
    final String displayDate = appointmentDate ?? (controller.selectedDate ?? 'Chưa chọn');
    final String displayTime = appointmentTime ?? (controller.selectedTime ?? 'Chưa chọn');
    final String displayRoom = clinicRoom ?? (controller.selectedClinicRoom ?? 'Chưa phân phòng');
    final String displaySymptom = symptom ??
        (controller.symptom.trim().isNotEmpty ? controller.symptom : 'Không có');
    final String displayFee = estimatedFee ?? controller.estimatedFee;

    final bool isByDoctor = displayMethod == 'Theo bác sĩ';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.assignment, color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text(
                'THÔNG TIN ĐẶT LỊCH',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildInfoRow('Bệnh nhân:', displayPatient),
          _buildInfoRow('Cơ sở khám:', displayHospital),
          _buildInfoRow('Phương thức:', displayMethod),
          _buildInfoRow('Chuyên khoa:', displayDepartment),

          // Chỉ hiển thị Bác sĩ khi phương thức là "Theo bác sĩ"
          if (isByDoctor && displayDoctor != null && displayDoctor.isNotEmpty)
            _buildInfoRow('Bác sĩ:', displayDoctor),

          _buildInfoRow('Ngày khám:', displayDate),
          _buildInfoRow('Giờ khám:', displayTime),
          _buildInfoRow('Phòng khám:', displayRoom),
          _buildInfoRow('Triệu chứng:', displaySymptom),
          const Divider(height: 20, color: Color(0xFFCCCCCC)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.credit_card, color: AppColors.primary, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Phí khám dự kiến:',
                    style: TextStyle(color: Colors.black87, fontSize: 14),
                  ),
                ],
              ),
              Text(
                displayFee,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}