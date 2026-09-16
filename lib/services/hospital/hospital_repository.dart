import 'package:cloud_firestore/cloud_firestore.dart';

class HospitalRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Lấy toàn bộ bác sĩ từ Firebase
  Future<List<Map<String, dynamic>>> getAllDoctors() async {
    final snapshot = await _db.collection('doctors').get();

    return snapshot.docs.map((doc) {
      final data = doc.data();

      return {
        'id': doc.id,
        ...data,
      };
    }).toList();
  }

  /// Chuẩn hóa tiếng Việt để tìm kiếm:
  /// "Tiêu Hóa" -> "tieu hoa"
  /// "Tim Mạch" -> "tim mach"
  String _normalize(String text) {
    var result = text.toLowerCase().trim();

    const vietnameseMap = {
      'à': 'a',
      'á': 'a',
      'ạ': 'a',
      'ả': 'a',
      'ã': 'a',
      'â': 'a',
      'ầ': 'a',
      'ấ': 'a',
      'ậ': 'a',
      'ẩ': 'a',
      'ẫ': 'a',
      'ă': 'a',
      'ằ': 'a',
      'ắ': 'a',
      'ặ': 'a',
      'ẳ': 'a',
      'ẵ': 'a',
      'è': 'e',
      'é': 'e',
      'ẹ': 'e',
      'ẻ': 'e',
      'ẽ': 'e',
      'ê': 'e',
      'ề': 'e',
      'ế': 'e',
      'ệ': 'e',
      'ể': 'e',
      'ễ': 'e',
      'ì': 'i',
      'í': 'i',
      'ị': 'i',
      'ỉ': 'i',
      'ĩ': 'i',
      'ò': 'o',
      'ó': 'o',
      'ọ': 'o',
      'ỏ': 'o',
      'õ': 'o',
      'ô': 'o',
      'ồ': 'o',
      'ố': 'o',
      'ộ': 'o',
      'ổ': 'o',
      'ỗ': 'o',
      'ơ': 'o',
      'ờ': 'o',
      'ớ': 'o',
      'ợ': 'o',
      'ở': 'o',
      'ỡ': 'o',
      'ù': 'u',
      'ú': 'u',
      'ụ': 'u',
      'ủ': 'u',
      'ũ': 'u',
      'ư': 'u',
      'ừ': 'u',
      'ứ': 'u',
      'ự': 'u',
      'ử': 'u',
      'ữ': 'u',
      'ỳ': 'y',
      'ý': 'y',
      'ỵ': 'y',
      'ỷ': 'y',
      'ỹ': 'y',
      'đ': 'd',
    };

    vietnameseMap.forEach((key, value) {
      result = result.replaceAll(key, value);
    });

    return result;
  }

  /// Tìm bác sĩ phù hợp với câu hỏi
  Future<List<Map<String, dynamic>>> searchDoctors(
      String userMessage,
      ) async {
    final doctors = await getAllDoctors();

    final query = _normalize(userMessage);

    // Tách câu hỏi thành các từ
    final queryWords = query
        .split(RegExp(r'[^a-z0-9]+'))
        .where((word) => word.length >= 2)
        .toSet();

    final results = <Map<String, dynamic>>[];

    for (final doctor in doctors) {
      int score = 0;

      final name = _normalize(
        doctor['name']?.toString() ?? '',
      );

      final department = _normalize(
        doctor['department']?.toString() ?? '',
      );

      final departmentName = _normalize(
        doctor['departmentName']?.toString() ?? '',
      );

      final specialty = _normalize(
        doctor['specialty']?.toString() ?? '',
      );

      final keywords = (doctor['keywords'] as List?)
          ?.map((e) => _normalize(e.toString()))
          .toList() ??
          [];

      // ---------------------------------------
      // 1. Tìm chính xác tên bác sĩ
      // ---------------------------------------
      if (name.isNotEmpty && query.contains(name)) {
        score += 100;
      }

      // ---------------------------------------
      // 2. Tìm khoa
      // ---------------------------------------
      if (department.isNotEmpty && query.contains(department)) {
        score += 50;
      }

      if (departmentName.isNotEmpty &&
          query.contains(departmentName)) {
        score += 50;
      }

      // ---------------------------------------
      // 3. Tìm chuyên môn
      // ---------------------------------------
      if (specialty.isNotEmpty) {
        for (final word in queryWords) {
          if (specialty.contains(word)) {
            score += 10;
          }
        }
      }

      // ---------------------------------------
      // 4. Tìm keywords Firebase
      // ---------------------------------------
      for (final keyword in keywords) {
        if (keyword.isNotEmpty && query.contains(keyword)) {
          score += 30;
        }
      }

      // ---------------------------------------
      // Có điểm thì đưa vào kết quả
      // ---------------------------------------
      if (score > 0) {
        results.add({
          ...doctor,
          '_score': score,
        });
      }
    }

    // Bác sĩ phù hợp nhất lên đầu
    results.sort((a, b) {
      final scoreA = a['_score'] as int;
      final scoreB = b['_score'] as int;

      return scoreB.compareTo(scoreA);
    });

    return results.take(5).toList();
  }
}