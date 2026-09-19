import 'package:flutter/material.dart';
import 'package:smarthospital/shared/theme/app_colors.dart';
import '../../../data/mock/doctor_mock_data.dart';
import '../../../models/doctor_model.dart';
import '../controllers/appointment_controller.dart';
import '../widgets/doctor_card.dart';

class SelectDoctorScreen extends StatefulWidget {
  const SelectDoctorScreen({super.key});

  @override
  State<SelectDoctorScreen> createState() => _SelectDoctorScreenState();
}

class _SelectDoctorScreenState extends State<SelectDoctorScreen> {
  List<DoctorModel> _displayedDoctors = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _displayedDoctors = DoctorMockData.doctors;
  }

  void _filterDoctors(String query) {
    setState(() {
      _displayedDoctors = DoctorMockData.doctors.where((doc) {
        return doc.name.toLowerCase().contains(query.toLowerCase()) ||
            doc.department.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Thanh gạch ngang nhỏ trên đỉnh sheet
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header: Icon + Tiêu đề + Nút đóng X
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.person_search, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    'Chọn bác sĩ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.black54),
                onPressed: () => Navigator.pop(context), // Bấm X thoát mà không chọn
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Ô tìm kiếm bác sĩ
          TextField(
            controller: _searchController,
            onChanged: _filterDoctors,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm bác sĩ... (VD: "nghia...")',
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: AppColors.primary),
              contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Danh sách bác sĩ
          Expanded(
            child: ListView.separated(
              itemCount: _displayedDoctors.length,
              separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFEEEEEE)),
              itemBuilder: (context, index) {
                final doctor = _displayedDoctors[index];
                return DoctorCard(
                  doctor: doctor,
                    onTap: () {
                      final controller = AppointmentController();

                      // 1. Lưu thông tin Bác sĩ, Chuyên khoa & Phòng khám của bác sĩ đó vào Controller
                      controller.selectedDoctor = doctor.name;
                      controller.selectedDepartment = doctor.department;
                      controller.selectedClinicRoom = doctor.clinicRoom;

                      // 2. Reset lại ngày/giờ cũ nếu người dùng đã từng chọn trước đó
                      controller.resetAfterStep2();

                      // 3. Đóng BottomSheet và trả về dữ liệu đầy đủ
                      Navigator.pop(context, {
                        'doctor': doctor.name,
                        'department': doctor.department,
                        'clinicRoom': doctor.clinicRoom,
                      });
                    }
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}