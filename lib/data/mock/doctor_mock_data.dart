import '../../models/doctor_model.dart';

class DoctorMockData {
  static final List<DoctorModel> doctors = [
    DoctorModel(
      id: 'doc_1',
      name: 'NGUYỄN TRỌNG NGHĨA',
      department: 'Da Liễu',
      clinicRoom: 'PK Da Liễu và Bỏng (P.605 Nhà K1)',
      experienceYears: 10,
      avatarUrl: '',
      consultationFee: 300000,
    ),
    DoctorModel(
      id: 'doc_2',
      name: 'PHAN THANH THỦY',
      department: 'Nội - Hô hấp',
      clinicRoom: 'Phòng khám Hô hấp (P.302 Nhà A5)',
      experienceYears: 15,
      avatarUrl: '',
      consultationFee: 500000,
    ),
    DoctorModel(
      id: 'doc_3',
      name: 'ĐẶNG NHẬT QUANG',
      department: 'Ngoại - Chỉnh Hình & Cột Sống',
      clinicRoom: 'Phòng khám Chỉnh Hình 3 (P.401 Nhà K1)',
      experienceYears: 8,
      avatarUrl: '',
      consultationFee: 350000,
    ),
    DoctorModel(
      id: 'doc_4',
      name: 'VŨ TRỌNG HÙNG',
      department: 'Sản - Phụ khoa',
      clinicRoom: 'Phòng khám Phụ khoa (P.108 Nhà B)',
      experienceYears: 12,
      avatarUrl: '',
      consultationFee: 400000,
    ),
    DoctorModel(
      id: 'doc_5',
      name: 'THÂN ĐỨC TÀI NHÂN',
      department: 'Nội - Tim Mạch',
      clinicRoom: 'Viện Tim mạch - PK Tim mạch 1 (P.205 Nhà H)',
      experienceYears: 18,
      avatarUrl: '',
      consultationFee: 500000,
    ),
  ];
}