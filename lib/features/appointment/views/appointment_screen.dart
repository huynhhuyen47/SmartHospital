import 'package:flutter/material.dart';
import 'package:smarthospital/shared/theme/app_colors.dart';
import 'package:smarthospital/services/maps/maps_service.dart';
import '../../../app/routes.dart';
import '../controllers/appointment_controller.dart';
import '../widgets/booking_stepper.dart';
import 'select_department_screen.dart';
import 'select_doctor_screen.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  String? selectedHospital;
  String? selectedMethod; // 'department', 'doctor'

  String? selectedDepartment;
  String? selectedDoctor;
  String? selectedClinicRoom;

  void _showHospitalBottomSheet(BuildContext pageContext) {
    // Lấy danh sách bệnh viện từ mapsService
    final hospitals = mapsService.danhSachBenhVien;

    showModalBottomSheet(
      context: pageContext,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Tiêu đề
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.location_on, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text(
                        'Chọn cơ sở khám',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(modalContext),
                  ),
                ],
              ),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Tự động duyệt qua đúng 3 bệnh viện từ mapsService
              // Tháo từng Widget ra chèn thẳng vào children
              ...hospitals.map((hospital) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHospitalItem(
                      modalContext,
                      hospital.name,
                      hospital.address, // hoặc thuộc tính chứa địa chỉ của model BenhVien
                    ),
                    const Divider(height: 1),
                  ],
                );
              }).toList(),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHospitalItem(
      BuildContext modalContext,
      String name,
      String address,
      ) {
    final bool isSelected = selectedHospital == name;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.location_on,
          color: isSelected ? AppColors.primary : Colors.grey.shade600,
        ),
      ),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          color: isSelected ? AppColors.primary : Colors.black87,
        ),
      ),
      subtitle: Text(
        address,
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
      trailing: Icon(
        isSelected ? Icons.check_circle : Icons.chevron_right,
        color: isSelected ? AppColors.primary : Colors.grey,
      ),
      onTap: () {
        final controller = AppointmentController();
        controller.selectedHospital = name;
        setState(() {
          selectedHospital = name;
        });
        Navigator.pop(modalContext);
      },
    );
  }

  Future<void> _onSelectMethod(String method) async {
    final controller = AppointmentController();
    setState(() => selectedMethod = method);

    if (method == 'department') {
      final result = await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (modalContext) => const SelectDepartmentScreen(),
      );
      if (result != null && result is Map<String, dynamic>) {
        final String deptName = result['name'] ?? result['department'];
        final String? room = result['clinicRoom'];

        controller.selectedDepartment = deptName;
        controller.selectedClinicRoom = room;
        controller.selectedDoctor = null;
        controller.resetAfterStep2();

        setState(() {
          selectedDepartment = deptName;
          selectedClinicRoom = room;
          selectedDoctor = null;
        });
      }
    } else if (method == 'doctor') {
      final result = await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (modalContext) => const SelectDoctorScreen(),
      );
      if (result != null && result is Map<String, dynamic>) {
        final String docName = result['doctor'];
        final String deptName = result['department'];
        final String? room = result['clinicRoom'];

        controller.selectedDoctor = docName;
        controller.selectedDepartment = deptName;
        controller.selectedClinicRoom = room;
        controller.resetAfterStep2();

        setState(() {
          selectedDoctor = docName;
          selectedDepartment = deptName;
          selectedClinicRoom = room;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppointmentController();
    final bool hasHospital = selectedHospital != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF8),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Phương thức',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // 1. BookingStepper dùng chung
          const BookingStepper(currentStep: 2),
          const Divider(height: 1),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🩺 Chọn phương thức đặt lịch',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Đặt lịch khám cho: ${controller.displayPatientName}',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 16),

                  // Khung chọn cơ sở
                  InkWell(
                    onTap: () => _showHospitalBottomSheet(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: hasHospital
                                ? AppColors.primary
                                : Colors.grey,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              selectedHospital ?? 'Chưa chọn cơ sở khám',
                              style: TextStyle(
                                color: hasHospital
                                    ? Colors.black87
                                    : Colors.grey,
                                fontWeight: hasHospital
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                          if (hasHospital)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Đổi',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          else
                            const Icon(
                              Icons.chevron_right,
                              color: Colors.grey,
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Danh sách các phương thức
                  Opacity(
                    opacity: hasHospital ? 1.0 : 0.4,
                    child: IgnorePointer(
                      ignoring: !hasHospital,
                      child: Column(
                        children: [
                          _buildOptionCard(
                            value: 'department',
                            title: 'Theo chuyên khoa',
                            subtitle: 'Tìm bác sĩ theo chuyên khoa',
                            selectedDetail: selectedDepartment,
                            icon: Icons.medical_services_outlined,
                          ),
                          const SizedBox(height: 12),
                          _buildOptionCard(
                            value: 'doctor',
                            title: 'Theo bác sĩ',
                            subtitle: 'Chọn bác sĩ mong muốn',
                            selectedDetail: selectedDoctor,
                            icon: Icons.person_search_outlined,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Nút bấm phía dưới (Đã bọc ListenableBuilder)
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Quay lại',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ListenableBuilder(
                    listenable: controller,
                    builder: (context, child) {
                      final bool canProceedLocal = selectedHospital != null &&
                          ((selectedMethod == 'department' &&
                              selectedDepartment != null) ||
                              (selectedMethod == 'doctor' &&
                                  selectedDoctor != null));

                      return ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: canProceedLocal
                              ? AppColors.primary
                              : Colors.grey.shade300,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: canProceedLocal
                            ? () {
                          final String methodText =
                          selectedMethod == 'doctor'
                              ? 'Theo bác sĩ'
                              : 'Theo chuyên khoa';

                          controller.setMethodInfo(
                            hospital: selectedHospital ?? '',
                            method: methodText,
                            department: selectedDepartment,
                            doctor: selectedDoctor,
                            clinicRoom: selectedClinicRoom,
                            fee: '300,000 VNĐ',
                          );
                          Navigator.pushNamed(
                              context, AppRoutes.selectDate);
                        }
                            : null,
                        child: const Text(
                          'Tiếp tục',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ], // Đóng ngoặc children của Column
      ), // Đóng ngoặc Scaffold
    );
  }

  Widget _buildOptionCard({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    String? selectedDetail,
  }) {
    final isSelected = selectedMethod == value;
    final bool hasDetail = selectedDetail != null;

    return GestureDetector(
      onTap: () => _onSelectMethod(value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : Colors.grey.shade200,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.grey,
                      width: isSelected ? 6 : 2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isSelected && hasDetail) ...[
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selectedDetail,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Đổi',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}