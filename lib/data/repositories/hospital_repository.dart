import 'package:cloud_firestore/cloud_firestore.dart';

/// Lấy dữ liệu từ Firebase và CHỌN RA phần liên quan đến câu hỏi
/// để gửi cho AI (thay vì gửi cả database).
class HospitalRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Bộ nhớ tạm (cache): tải Firebase 1 lần, các lần sau dùng lại
  List<Map<String, dynamic>>? _doctorsCache;
  List<Map<String, dynamic>>? _departmentsCache;
  Map<String, Map<String, dynamic>>? _hospitalCache;

  // ============================================================
  // PHẦN 1: LẤY DỮ LIỆU TỪ FIREBASE
  // ============================================================

  /// Lấy danh sách bác sĩ
  Future<List<Map<String, dynamic>>> getAllDoctors() async {
    if (_doctorsCache != null) return _doctorsCache!; // đã có thì dùng lại

    final snapshot = await _db.collection('doctors').get();

    final list = <Map<String, dynamic>>[];
    for (final doc in snapshot.docs) {
      final data = doc.data();
      data['id'] = doc.id; // thêm mã bác sĩ (DOC001...)
      list.add(data);
    }

    _doctorsCache = list;
    return list;
  }

  /// Lấy danh sách khoa
  Future<List<Map<String, dynamic>>> _getDepartments() async {
    if (_departmentsCache != null) return _departmentsCache!;

    final snapshot = await _db.collection('departments').get();

    final list = <Map<String, dynamic>>[];
    for (final doc in snapshot.docs) {
      final data = doc.data();
      data['id'] = doc.id; // DEP_TIEUHOA...
      list.add(data);
    }

    _departmentsCache = list;
    return list;
  }

  /// Lấy thông tin chung: hotline, giờ làm việc, chi nhánh, phí mặc định
  Future<Map<String, Map<String, dynamic>>> _getHospitalInfo() async {
    if (_hospitalCache != null) return _hospitalCache!;

    final snapshot = await _db.collection('hospital_info').get();

    final info = <String, Map<String, dynamic>>{};
    for (final doc in snapshot.docs) {
      info[doc.id] = doc.data(); // 'general', 'branches', 'fees'...
    }

    _hospitalCache = info;
    return info;
  }

  // ============================================================
  // PHẦN 2: XỬ LÝ TIẾNG VIỆT (bỏ dấu, so khớp từ)
  // ============================================================

  // Mỗi chữ không dấu đi kèm các chữ có dấu tương ứng
  static const _accentGroups = {
    'a': 'àáạảãâầấậẩẫăằắặẳẵ',
    'e': 'èéẹẻẽêềếệểễ',
    'i': 'ìíịỉĩ',
    'o': 'òóọỏõôồốộổỗơờớợởỡ',
    'u': 'ùúụủũưừứựửữ',
    'y': 'ỳýỵỷỹ',
    'd': 'đ',
  };

  /// Bỏ dấu: "Tiêu Hóa" -> "tieu hoa"
  String _removeAccents(String text) {
    var result = text.toLowerCase().trim();

    _accentGroups.forEach((plain, accented) {
      for (final ch in accented.split('')) {
        result = result.replaceAll(ch, plain);
      }
    });

    // Xử lý thêm trường hợp dấu bị tách rời khỏi chữ
    result = result.replaceAll(RegExp(r'[\u0300-\u036f]'), '');
    return result;
  }

  /// Chữ thường, bỏ dấu câu (giữ nguyên dấu tiếng Việt)
  String _cleanText(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true), ' ')
      .trim();

  /// Câu có chứa TỪ NGUYÊN VẸN này không?
  /// Ví dụ: "ho" khớp "tôi bị ho" nhưng KHÔNG khớp "cho" hay "khoa"
  bool _containsWord(String text, String word) =>
      word.isNotEmpty && ' $text '.contains(' $word ');

  /// Câu có chứa một trong các từ này không?
  bool _hasAny(String text, List<String> words) =>
      words.any((w) => _containsWord(text, w));

  /// Câu hỏi có chứa từ khóa này không?
  /// - Từ ngắn (ho, mắt, tim...): so sánh CÓ DẤU, để "mất ngủ" không khớp "mắt"
  /// - Từ dài: so sánh KHÔNG DẤU, để người dùng gõ thiếu dấu vẫn tìm được
  bool _matchesKeyword(String rawQuestion, String normQuestion, String keyword) {
    final kw = keyword.toLowerCase().trim();
    if (kw.isEmpty) return false;

    final kwNoAccent = _removeAccents(kw);
    final isShortWord = !kwNoAccent.contains(' ') && kwNoAccent.length <= 3;

    if (isShortWord) return _containsWord(rawQuestion, kw);
    return _containsWord(normQuestion, kwNoAccent);
  }

  // Các từ vô nghĩa khi tìm kiếm (không cộng điểm)
  static final Set<String> _stopWords = ('toi muon tim nguoi kham van de ve bi '
      'co la va cho can hoi bac si benh vien khoa the nao nay xin oi ong ba '
      'chau cua cac nhung mot gi duoc khong nhe minh em anh chi')
      .split(' ')
      .toSet();

  // ============================================================
  // PHẦN 3: TÌM BÁC SĨ (chấm điểm)
  // ============================================================

  /// Chấm điểm 1 bác sĩ theo câu hỏi. Điểm càng cao càng phù hợp.
  int _scoreDoctor(
      Map<String, dynamic> d,
      String raw,
      String norm,
      Set<String> words,
      ) {
    var score = 0;

    // 1. Câu hỏi có nói tên bác sĩ: +100 (đủ tên) hoặc +60 (2 từ cuối)
    final name = _removeAccents(d['name']?.toString() ?? '');
    final nameParts = name.split(' ');
    final shortName = nameParts.length >= 2
        ? nameParts.sublist(nameParts.length - 2).join(' ')
        : name;

    if (_containsWord(norm, name)) {
      score += 100;
    } else if (_containsWord(norm, shortName)) {
      score += 60;
    }

    // 2. Câu hỏi có nói tên khoa: +50
    if (_matchesKeyword(raw, norm, d['departmentName']?.toString() ?? '')) {
      score += 50;
    }

    // 3. Câu hỏi có từ khóa (đau bụng, mụn...): +30 mỗi từ
    for (final keyword in (d['keywords'] as List? ?? [])) {
      if (_matchesKeyword(raw, norm, keyword.toString())) {
        score += 30;
      }
    }

    // 4. Câu hỏi có từ trùng với chuyên môn: +10 mỗi từ
    final specialtyWords = _removeAccents(d['specialty']?.toString() ?? '')
        .split(RegExp(r'[^a-z0-9]+'))
        .toSet();
    for (final w in words) {
      if (specialtyWords.contains(w)) score += 10;
    }

    return score;
  }

  /// Tìm tối đa 3 bác sĩ phù hợp nhất với câu hỏi
  Future<List<Map<String, dynamic>>> searchDoctors(String userMessage) async {
    final doctors = await getAllDoctors();

    final raw = _cleanText(userMessage); // có dấu
    final norm = _removeAccents(raw); // không dấu

    // Các từ có nghĩa trong câu hỏi (bỏ từ vô nghĩa)
    final words = norm
        .split(' ')
        .where((w) => w.length >= 3 && !_stopWords.contains(w))
        .toSet();

    final results = <Map<String, dynamic>>[];
    for (final d in doctors) {
      final score = _scoreDoctor(d, raw, norm, words);
      if (score >= 20) {
        // đủ điểm mới coi là phù hợp
        results.add({...d, '_score': score});
      }
    }

    // Điểm cao xếp trước
    results.sort((a, b) => (b['_score'] as int).compareTo(a['_score'] as int));
    return results.take(3).toList();
  }

  // ============================================================
  // PHẦN 4: TẠO ĐOẠN VĂN BẢN GỬI CHO AI
  // ============================================================

  // Từ báo hiệu câu hỏi về giờ làm việc / địa chỉ / liên hệ
  static const _infoWords = [
    'gio', 'lam viec', 'mo cua', 'dia chi', 'lien he',
    'so dien thoai', 'cap cuu', 'chi nhanh', 'website', 'hotline',
    'thong tin', 'gioi thieu',
  ];

  /// Hàm chính: chỉ lấy dữ liệu LIÊN QUAN đến câu hỏi
  Future<String> buildContext(String userMessage) async {
    final raw = _cleanText(userMessage);
    final norm = _removeAccents(raw);

    final doctors = await searchDoctors(userMessage);
    final hospital = await _getHospitalInfo();

    // Câu hỏi đang hỏi về vấn đề gì?
    final asksInfo = _hasAny(norm, _infoWords);
    final asksPlace = asksInfo || _hasAny(norm, ['o dau']);
    final asksFee = _hasAny(norm, ['phi', 'gia', 'bao nhieu tien', 'chi phi']);
    final asksDepartment = _hasAny(
        norm, ['khoa', 'tang', 'toa nha', 'phong', 'vi tri', 'o dau']);
    // Triệu chứng nguy hiểm -> gửi thêm thông tin cấp cứu 24/7
    final asksEmergency = _hasAny(norm, [
      'ho ra mau', 'dau nguc', 'kho tho', 'dot quy', 'ngat', 'chay mau',
      'dau dau du doi',
    ]);
    final asksSchedule = _hasAny(norm, [
      'lich', 'ngay mai', 'ngay kia', 'con cho', 'con trong',
      'khung gio', 'buoi sang', 'buoi chieu', 'dat lich',
    ]);

    // Ghép từng phần, phần nào không cần thì bỏ qua
    final buf = StringBuffer();

    buf.write(await _doctorPart(doctors, asksInfo)); // bác sĩ

    final general = hospital['general'] ?? {};
    buf.writeln('\nHOTLINE: ${general['hotline'] ?? ''}'); // luôn có

    if (asksPlace || asksEmergency) buf.write(_infoPart(hospital)); // giờ, địa chỉ    if (doctors.isEmpty && asksFee) buf.write(_feePart(hospital)); // phí chung
    if (asksDepartment) buf.write(await _departmentPart(doctors)); // khoa
    if (doctors.isNotEmpty && asksSchedule) {
      buf.write(await _schedulePart(doctors)); // lịch khám
    }

    return buf.toString();
  }

  /// Phần bác sĩ
  Future<String> _doctorPart(
      List<Map<String, dynamic>> doctors,
      bool skipCatalog,
      ) async {
    final buf = StringBuffer();

    if (doctors.isNotEmpty) {
      // Có bác sĩ phù hợp: gửi thông tin đầy đủ
      buf.writeln('BÁC SĨ PHÙ HỢP:');
      for (final d in doctors) {
        buf.writeln(_doctorLine(d));
      }
    } else if (!skipCatalog) {
      // Không khớp: gửi danh mục ngắn để AI tự đối chiếu
      buf.writeln(
          'KHÔNG có bác sĩ khớp trực tiếp. DANH MỤC BÁC SĨ (đối chiếu ngữ nghĩa):');
      for (final d in await getAllDoctors()) {
        buf.writeln(
            '- BS ${d['name']} | Khoa ${d['departmentName']} | ${d['specialty']}');
      }
    }
    return buf.toString();
  }

  /// Phần giờ làm việc + địa chỉ các cơ sở
  String _infoPart(Map<String, Map<String, dynamic>> hospital) {
    final buf = StringBuffer();

    final wh = hospital['working_hours'] ?? {};
    buf.writeln('GIỜ LÀM VIỆC: Sáng ${wh['morning']}, Chiều ${wh['afternoon']}, '
        '${wh['days']}, cấp cứu ${wh['emergency']}');

    final branches = hospital['branches'] ?? {};
    for (final b in branches.values) {
      if (b is Map) {
        buf.writeln('CƠ SỞ: ${b['name']} - ${b['address']}');
      }
    }
    return buf.toString();
  }

  /// Phần phí khám mặc định
  String _feePart(Map<String, Map<String, dynamic>> hospital) {
    final f = hospital['fees'] ?? {};
    return 'PHÍ KHÁM MẶC ĐỊNH: khám thường ${_money(f['default_normal_exam'])} VNĐ, '
        'khám dịch vụ ${_money(f['default_service_exam'])} VNĐ\n';
  }

  /// Phần khoa và vị trí
  Future<String> _departmentPart(List<Map<String, dynamic>> doctors) async {
    final departments = await _getDepartments();

    // Có bác sĩ phù hợp thì chỉ lấy khoa của họ, không thì lấy tất cả
    final ids = doctors.map((d) => d['departmentId']).toSet();
    final list = ids.isEmpty
        ? departments
        : departments.where((x) => ids.contains(x['id'])).toList();

    final buf = StringBuffer('\nKHOA:\n');
    for (final x in list) {
      buf.writeln('- ${x['name']}: ${x['location']}. ${x['description']}');
    }
    return buf.toString();
  }

  /// Phần lịch khám (chỉ của các bác sĩ phù hợp, từ hôm nay trở đi)
  Future<String> _schedulePart(List<Map<String, dynamic>> doctors) async {
    final doctorIds = doctors.map((d) => d['id'].toString()).toList();

    final snapshot = await _db
        .collection('schedules')
        .where('doctorId', whereIn: doctorIds)
        .get();

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);

    // Bỏ lịch đã qua, sắp xếp theo ngày
    final schedules = snapshot.docs
        .map((s) => s.data())
        .where((s) => !(s['date'] as Timestamp).toDate().isBefore(startOfToday))
        .toList();
    schedules.sort(
            (a, b) => (a['date'] as Timestamp).compareTo(b['date'] as Timestamp));

    final buf = StringBuffer('\nLỊCH KHÁM:\n');
    if (schedules.isEmpty) buf.writeln('- Chưa có lịch sắp tới.');

    for (final s in schedules) {
      final doctor = doctors.firstWhere((d) => d['id'] == s['doctorId']);
      final date = (s['date'] as Timestamp).toDate();
      final slotsLeft =
          (s['maxPatients'] as int) - (s['currentPatients'] as int);

      buf.writeln('- BS ${doctor['name']}: ${_two(date.day)}/${_two(date.month)} '
          '${s['shift']}, giờ: ${(s['timeSlots'] as List).join(", ")} '
          '(${slotsLeft > 0 ? "còn $slotsLeft chỗ" : "đã kín lịch"})');
    }
    return buf.toString();
  }

  // ============================================================
  // HÀM NHỎ: ĐỊNH DẠNG
  // ============================================================

  /// 1 dòng thông tin bác sĩ
  String _doctorLine(Map<String, dynamic> d) {
    final room = d['room'] ?? d['clinicRoom'] ?? '';
    final status = d['isAvailable'] == true ? 'Đang nhận khám' : 'Tạm nghỉ';
    return '- BS ${d['name']} | Khoa ${d['departmentName']} | ${d['specialty']} | '
        '${d['degree']} | ${d['experienceYears']} năm KN | Phòng: $room | '
        'Phí: ${_money(d['consultationFee'])} VNĐ | $status';
  }

  /// 300000 -> "300.000"
  String _money(dynamic v) {
    final n = (v as num?)?.toInt() ?? 0;
    return n
        .toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
  }

  /// 5 -> "05"
  String _two(int n) => n.toString().padLeft(2, '0');
}