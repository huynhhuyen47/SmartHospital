import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class FirestoreSeeder {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<void> seedAllData() async {
    try {
      debugPrint('Đang bắt đầu đẩy dữ liệu lên Firestore...');

      await _seedDepartments();
      await _seedDoctors();
      await _seedHospitalInfo();
      await _seedServices();
      await _seedSchedules();

      debugPrint('Đẩy dữ liệu thành công!');
    } catch (e) {
      debugPrint('Lỗi khi đẩy dữ liệu: $e');
    }
  }

  // 1. COLLECTION: departments (10 Khoa)
  static Future<void> _seedDepartments() async {
    final departments = {
      'DEP_TIEUHOA': {
        'id': 'DEP_TIEUHOA',
        'name': 'Khoa Tiêu Hóa',
        'description': 'Khám và điều trị các bệnh lý dạ dày, đại tràng, gan mật.',
        'location': 'Tầng 7 - Tòa Nhà K1',
      },
      'DEP_DALIEU': {
        'id': 'DEP_DALIEU',
        'name': 'Khoa Da Liễu',
        'description': 'Điều trị mụn, dị ứng, viêm da cơ địa và các bệnh ngoài da.',
        'location': 'Phòng 2A-224',
      },
      'DEP_TIMMACH': {
        'id': 'DEP_TIMMACH',
        'name': 'Khoa Tim Mạch',
        'description': 'Chẩn đoán và điều trị bệnh lý tim mạch, huyết áp.',
        'location': 'Tầng 3 - Tòa Nhà C',
      },
      'DEP_THANKINH': {
        'id': 'DEP_THANKINH',
        'name': 'Khoa Thần Kinh',
        'description': 'Điều trị đau đầu, chóng mặt, mất ngủ, rối loạn tiền đình.',
        'location': 'Tầng 5 - Tòa Nhà K1',
      },
      'DEP_COXUONGKHOP': {
        'id': 'DEP_COXUONGKHOP',
        'name': 'Khoa Cơ Xương Khớp',
        'description': 'Khám các bệnh lý về xương khớp, gout, thoái hóa cột sống.',
        'location': 'Tầng 2 - Tòa Nhà B',
      },
      'DEP_HOHAP': {
        'id': 'DEP_HOHAP',
        'name': 'Khoa Hô Hấp',
        'description': 'Điều trị viêm phổi, hen suyễn, viêm phế quản.',
        'location': 'Tầng 4 - Tòa Nhà C',
      },
      'DEP_NOITIET': {
        'id': 'DEP_NOITIET',
        'name': 'Khoa Nội Tiết',
        'description': 'Khám tiểu đường, tuyến giáp, rối loạn chuyển hóa.',
        'location': 'Tầng 6 - Tòa Nhà K1',
      },
      'DEP_MAT': {
        'id': 'DEP_MAT',
        'name': 'Khoa Mắt',
        'description': 'Khám thị lực, viêm kết mạc, đục thủy tinh thể.',
        'location': 'Tầng 1 - Tòa Nhà D',
      },
      'DEP_TAIMUIHONG': {
        'id': 'DEP_TAIMUIHONG',
        'name': 'Khoa Tai Mũi Họng',
        'description': 'Điều trị viêm xoang, viêm amidan, viêm tai giữa.',
        'location': 'Tầng 2 - Tòa Nhà D',
      },
      'DEP_NHI': {
        'id': 'DEP_NHI',
        'name': 'Khoa Nhi',
        'description': 'Khám và điều trị tổng quát cho trẻ em dưới 16 tuổi.',
        'location': 'Tầng 1 - Tòa Nhà K2',
      },
    };

    for (var entry in departments.entries) {
      await _db.collection('departments').doc(entry.key).set(entry.value);
    }
  }

  // 2. COLLECTION: doctors (10 Bác sĩ đầy đủ Keywords)
  static Future<void> _seedDoctors() async {
    final doctors = {
      'DOC001': {
        'doctorId': 'DOC001',
        'name': 'Lê Văn Hiệp',
        'departmentId': 'DEP_TIEUHOA',
        'departmentName': 'Tiêu Hóa',
        'specialty': 'Khám các bệnh lý dạ dày, đại tràng, tiêu hóa',
        'keywords': ['tiêu hóa', 'dạ dày', 'đại tràng', 'đau bụng', 'ợ chua', 'đầy hơi', 'buồn nôn', 'trào ngược', 'viêm loét', 'táo bón', 'tiêu chảy', 'đi ngoài', 'khó tiêu'],
        'degree': 'Ths.BSCKI',
        'room': 'PK Tiêu Hóa (P.705 Nhà K1)',
        'experienceYears': 15,
        'consultationFee': 300000,
        'rating': 4.9,
        'isAvailable': true,
      },
      'DOC002': {
        'doctorId': 'DOC002',
        'name': 'Dương Thị Hằng',
        'departmentId': 'DEP_DALIEU',
        'departmentName': 'Da Liễu',
        'specialty': 'Điều trị mụn, nấm da, viêm da cơ địa',
        'keywords': ['da liễu', 'mụn', 'ngứa', 'dị ứng', 'mẩn đỏ', 'nổi cục', 'viêm da', 'vảy nến', 'rụng tóc', 'nấm', 'lang ben'],
        'degree': 'BSCK II',
        'room': 'Phòng 2A-224',
        'experienceYears': 18,
        'consultationFee': 150000,
        'rating': 4.8,
        'isAvailable': true,
      },
      'DOC003': {
        'doctorId': 'DOC003',
        'name': 'Trần Nhật Minh',
        'departmentId': 'DEP_TIMMACH',
        'departmentName': 'Tim Mạch',
        'specialty': 'Điều trị cao huyết áp, thiếu máu cơ tim',
        'keywords': ['tim mạch', 'huyết áp', 'nhồi máu', 'đau ngực', 'tức ngực', 'khó thở', 'hồi hộp', 'tim đập nhanh', 'đột quỵ', 'suy tim'],
        'degree': 'Tiến sỹ/BSCKII',
        'room': 'Phòng 301 Nhà C',
        'experienceYears': 20,
        'consultationFee': 300000,
        'rating': 5.0,
        'isAvailable': true,
      },
      'DOC004': {
        'doctorId': 'DOC004',
        'name': 'Phạm Ngọc Thạch',
        'departmentId': 'DEP_THANKINH',
        'departmentName': 'Thần Kinh',
        'specialty': 'Điều trị rối loạn tiền đình, mất ngủ mãn tính',
        'keywords': ['thần kinh', 'đau đầu', 'chóng mặt', 'mất ngủ', 'tiền đình', 'động kinh', 'tê bì', 'run tay chân', 'suy giảm trí nhớ', 'co giật'],
        'degree': 'Ths.BS',
        'room': 'Phòng 502 Nhà K1',
        'experienceYears': 12,
        'consultationFee': 150000,
        'rating': 4.7,
        'isAvailable': true,
      },
      'DOC005': {
        'doctorId': 'DOC005',
        'name': 'Nguyễn Trọng Tài',
        'departmentId': 'DEP_COXUONGKHOP',
        'departmentName': 'Cơ Xương Khớp',
        'specialty': 'Nội soi khớp, điều trị thoái hóa cột sống',
        'keywords': ['xương khớp', 'đau lưng', 'mỏi vai gáy', 'thoái hóa', 'gout', 'gút', 'đau nhức', 'trật khớp', 'thoát vị đĩa đệm', 'viêm khớp'],
        'degree': 'PGS.TS',
        'room': 'Phòng 201 Nhà B',
        'experienceYears': 25,
        'consultationFee': 300000,
        'rating': 4.9,
        'isAvailable': false,
      },
      'DOC006': {
        'doctorId': 'DOC006',
        'name': 'Bùi Thị Lan',
        'departmentId': 'DEP_HOHAP',
        'departmentName': 'Hô Hấp',
        'specialty': 'Chuyên khoa hô hấp, hen phế quản',
        'keywords': ['hô hấp', 'ho', 'ho khan', 'ho có đờm', 'hen suyễn', 'viêm phổi', 'khó thở', 'tức ngực', 'Lao', 'viêm phế quản'],
        'degree': 'BSCK I',
        'room': 'Phòng 410 Nhà C',
        'experienceYears': 10,
        'consultationFee': 150000,
        'rating': 4.6,
        'isAvailable': true,
      },
      'DOC007': {
        'doctorId': 'DOC007',
        'name': 'Vũ Đức Đam',
        'departmentId': 'DEP_NOITIET',
        'departmentName': 'Nội Tiết',
        'specialty': 'Bệnh lý tuyến giáp, đái tháo đường',
        'keywords': ['nội tiết', 'tiểu đường', 'tuyến giáp', 'bướu cổ', 'giảm cân đột ngột', 'thừa cân', 'rối loạn hoocmon', 'đường huyết'],
        'degree': 'Ths.BSCKII',
        'room': 'Phòng 605 Nhà K1',
        'experienceYears': 22,
        'consultationFee': 300000,
        'rating': 4.8,
        'isAvailable': true,
      },
      'DOC008': {
        'doctorId': 'DOC008',
        'name': 'Hoàng Thanh Thủy',
        'departmentId': 'DEP_MAT',
        'departmentName': 'Mắt',
        'specialty': 'Tật khúc xạ, phẫu thuật Phaco',
        'keywords': ['mắt', 'nhãn khoa', 'đau mắt', 'mờ mắt', 'cận thị', 'viêm kết mạc', 'đau mắt đỏ', 'đục thủy tinh thể', 'chảy nước mắt', 'cườm nước'],
        'degree': 'BSCK I',
        'room': 'Phòng 102 Nhà D',
        'experienceYears': 8,
        'consultationFee': 150000,
        'rating': 4.5,
        'isAvailable': true,
      },
      'DOC009': {
        'doctorId': 'DOC009',
        'name': 'Đinh Quang Hưng',
        'departmentId': 'DEP_TAIMUIHONG',
        'departmentName': 'Tai Mũi Họng',
        'specialty': 'Phẫu thuật cắt amidan, viêm xoang mãn tính',
        'keywords': ['tai mũi họng', 'viêm họng', 'viêm xoang', 'sổ mũi', 'ngạt mũi', 'chảy máu cam', 'viêm tai', 'ù tai', 'amidan', 'khàn tiếng'],
        'degree': 'TS.BS',
        'room': 'Phòng 215 Nhà D',
        'experienceYears': 16,
        'consultationFee': 300000,
        'rating': 4.9,
        'isAvailable': true,
      },
      'DOC010': {
        'doctorId': 'DOC010',
        'name': 'Lý Thu Thảo',
        'departmentId': 'DEP_NHI',
        'departmentName': 'Nhi Khoa',
        'specialty': 'Khám sức khỏe tổng quát trẻ em, tư vấn dinh dưỡng',
        'keywords': ['nhi', 'trẻ em', 'em bé', 'sốt', 'biếng ăn', 'chậm lớn', 'trẻ khóc đêm', 'nôn trớ', 'phát ban', 'tiêm chủng'],
        'degree': 'Ths.BS',
        'room': 'Phòng 101 Nhà K2',
        'experienceYears': 14,
        'consultationFee': 150000,
        'rating': 4.8,
        'isAvailable': true,
      },
    };

    for (var entry in doctors.entries) {
      await _db.collection('doctors').doc(entry.key).set(entry.value);
    }
  }

  // 3. COLLECTION: hospital_info (Cấu hình chung & Các cơ sở)
  static Future<void> _seedHospitalInfo() async {
    final info = {
      'general': {
        'name': 'Bệnh viện Bạch Mai',
        'hotline': '1900 8888',
        'website': 'bachmai.gov.vn',
      },
      // BỔ SUNG 2 CHI NHÁNH THEO ĐÚNG UI CỦA APP
      'branches': {
        'HN': {
          'id': 'HN',
          'name': 'BỆNH VIỆN BẠCH MAI - HÀ NỘI',
          'address': 'Số 78, đường Giải Phóng, phường Kim Liên, Đống Đa, Hà Nội',
        },
        'NB': {
          'id': 'NB',
          'name': 'BỆNH VIỆN BẠCH MAI - NINH BÌNH',
          'address': 'Phường Liêm Tuyền, tỉnh Ninh Bình',
        }
      },
      'fees': {
        // Chỉ để giá trị MẶC ĐỊNH (Fallback) ở đây.
        // Giá thực tế sẽ đọc từ field 'consultationFee' của từng Bác sĩ.
        'default_normal_exam': 150000,
        'default_service_exam': 300000,
        'currency': 'VNĐ'
      },
      'working_hours': {
        'morning': '06:00 - 11:30',
        'afternoon': '13:30 - 16:30',
        'days': 'Thứ 2 - Chủ Nhật',
        'emergency': '24/7'
      }
    };

    for (var entry in info.entries) {
      await _db.collection('hospital_info').doc(entry.key).set(entry.value);
    }
  }

  // 4. COLLECTION: services (Tính năng chính)
  static Future<void> _seedServices() async {
    final services = {
      'booking': {
        'id': 'booking',
        'name': 'Đặt lịch khám',
        'icon': 'calendar_month',
        'isActive': true,
      },
      'doctor_search': {
        'id': 'doctor_search',
        'name': 'Tìm bác sĩ',
        'icon': 'search',
        'isActive': true,
      },
      'results': {
        'id': 'results',
        'name': 'Tra cứu kết quả',
        'icon': 'assignment',
        'isActive': true,
      },
      'telemedicine': {
        'id': 'telemedicine',
        'name': 'Tư vấn trực tuyến',
        'icon': 'video_call',
        'isActive': false, // Tính năng mở rộng sau này
      }
    };

    for (var entry in services.entries) {
      await _db.collection('services').doc(entry.key).set(entry.value);
    }
  }

  // 5. COLLECTION: schedules (10 Lịch làm việc động)
  static Future<void> _seedSchedules() async {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final day2 = DateTime(now.year, now.month, now.day + 2);
    final day3 = DateTime(now.year, now.month, now.day + 3);

    final schedules = {
      'SCH_DOC001_${tomorrow.millisecondsSinceEpoch}': {
        'doctorId': 'DOC001',
        'date': Timestamp.fromDate(tomorrow),
        'shift': 'Sáng',
        'timeSlots': ['07:00', '08:00', '09:00', '10:00'],
        'maxPatients': 40,
        'currentPatients': 12,
      },
      'SCH_DOC001_${day2.millisecondsSinceEpoch}': {
        'doctorId': 'DOC001',
        'date': Timestamp.fromDate(day2),
        'shift': 'Chiều',
        'timeSlots': ['13:30', '14:30', '15:30'],
        'maxPatients': 30,
        'currentPatients': 30, // Kín lịch
      },
      'SCH_DOC002_${tomorrow.millisecondsSinceEpoch}': {
        'doctorId': 'DOC002',
        'date': Timestamp.fromDate(tomorrow),
        'shift': 'Cả ngày',
        'timeSlots': ['08:00', '10:00', '14:00', '16:00'],
        'maxPatients': 50,
        'currentPatients': 5,
      },
      'SCH_DOC003_${day2.millisecondsSinceEpoch}': {
        'doctorId': 'DOC003',
        'date': Timestamp.fromDate(day2),
        'shift': 'Sáng',
        'timeSlots': ['07:30', '08:30', '09:30', '10:30'],
        'maxPatients': 30,
        'currentPatients': 10,
      },
      'SCH_DOC004_${day3.millisecondsSinceEpoch}': {
        'doctorId': 'DOC004',
        'date': Timestamp.fromDate(day3),
        'shift': 'Chiều',
        'timeSlots': ['13:30', '14:30', '15:30', '16:00'],
        'maxPatients': 25,
        'currentPatients': 2,
      },
      'SCH_DOC006_${tomorrow.millisecondsSinceEpoch}': {
        'doctorId': 'DOC006',
        'date': Timestamp.fromDate(tomorrow),
        'shift': 'Sáng',
        'timeSlots': ['07:00', '08:00', '09:00', '10:00', '11:00'],
        'maxPatients': 45,
        'currentPatients': 40,
      },
      'SCH_DOC007_${day2.millisecondsSinceEpoch}': {
        'doctorId': 'DOC007',
        'date': Timestamp.fromDate(day2),
        'shift': 'Chiều',
        'timeSlots': ['14:00', '15:00', '16:00'],
        'maxPatients': 20,
        'currentPatients': 15,
      },
      'SCH_DOC008_${day3.millisecondsSinceEpoch}': {
        'doctorId': 'DOC008',
        'date': Timestamp.fromDate(day3),
        'shift': 'Sáng',
        'timeSlots': ['08:00', '09:00', '10:00'],
        'maxPatients': 30,
        'currentPatients': 0,
      },
      'SCH_DOC009_${tomorrow.millisecondsSinceEpoch}': {
        'doctorId': 'DOC009',
        'date': Timestamp.fromDate(tomorrow),
        'shift': 'Cả ngày',
        'timeSlots': ['08:00', '09:00', '14:00', '15:00'],
        'maxPatients': 40,
        'currentPatients': 20,
      },
      'SCH_DOC010_${day2.millisecondsSinceEpoch}': {
        'doctorId': 'DOC010',
        'date': Timestamp.fromDate(day2),
        'shift': 'Sáng',
        'timeSlots': ['07:30', '08:30', '09:30', '10:30'],
        'maxPatients': 50,
        'currentPatients': 10,
      },
    };

    for (var entry in schedules.entries) {
      await _db.collection('schedules').doc(entry.key).set(entry.value);
    }
  }
}