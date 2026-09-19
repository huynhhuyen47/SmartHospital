import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../models/chat_message_model.dart';
import '../../../services/ai/gemini_service.dart';

class AiDoctorController extends ChangeNotifier {
  final GeminiService _geminiService;

  AiDoctorController({
    required GeminiService geminiService,
  }) : _geminiService = geminiService;

  final List<ChatMessage> messages = [
    ChatMessage(
      text: '''
👋 Xin chào! Tôi là trợ lý AI của Bệnh viện Bạch Mai.

Tôi có thể giúp bạn:
- Tư vấn sơ bộ về sức khỏe
- Hướng dẫn đặt lịch khám
- Tìm thông tin bác sĩ, khoa
- Giải đáp thắc mắc

Bạn có câu hỏi gì cho tôi?
''',
      isUser: false,
      time: DateTime.now(),
    ),
  ];

  bool isTyping = false;

  final TextEditingController textController =
  TextEditingController();

  // ============================================================
  // GỬI CÂU HỎI
  // ============================================================

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final question = text.trim();

    // ----------------------------------------------------------
    // 1. Hiển thị câu hỏi của người dùng
    // ----------------------------------------------------------

    messages.add(
      ChatMessage(
        text: question,
        isUser: true,
        time: DateTime.now(),
      ),
    );

    textController.clear();

    isTyping = true;
    notifyListeners();

    try {
      // --------------------------------------------------------
      // 2. Lấy dữ liệu bác sĩ trực tiếp từ Firebase
      // --------------------------------------------------------

      final dynamicContext = await _fetchHospitalContext();

      print('========== FIREBASE CONTEXT ==========');
      print(dynamicContext);
      print('======================================');

      // --------------------------------------------------------
      // 3. Gửi câu hỏi + dữ liệu Firebase cho Gemini
      // --------------------------------------------------------

      final aiResponse = await _geminiService.sendMessage(
        question,
        dynamicData: dynamicContext,
      );

      // --------------------------------------------------------
      // 4. Hiển thị câu trả lời của AI
      // --------------------------------------------------------

      messages.add(
        ChatMessage(
          text: aiResponse,
          isUser: false,
          time: DateTime.now(),
        ),
      );
    } catch (e) {
      print('LỖI CONTROLLER: $e');

      messages.add(
        ChatMessage(
          text:
          'Xin lỗi, kết nối đang gặp sự cố. Vui lòng thử lại sau ạ.',
          isUser: false,
          time: DateTime.now(),
        ),
      );
    } finally {
      isTyping = false;
      notifyListeners();
    }
  }

  Future<String> _fetchHospitalContext() async {
    final firestore = FirebaseFirestore.instance;

    final buffer = StringBuffer();

    // ============================================================
    // THÔNG TIN BỆNH VIỆN
    // ============================================================

    final hospitalSnapshot = await firestore
        .collection('hospital_info')
        .get();

    buffer.writeln('''
==============================
THÔNG TIN BỆNH VIỆN
==============================
''');

    for (final doc in hospitalSnapshot.docs) {
      buffer.writeln('''
DOCUMENT ID: ${doc.id}
DATA:
${doc.data()}
''');
    }

    // ============================================================
    // KHOA
    // ============================================================

    final departmentSnapshot = await firestore
        .collection('departments')
        .get();

    buffer.writeln('''
==============================
DANH SÁCH KHOA
==============================
''');

    for (final doc in departmentSnapshot.docs) {
      buffer.writeln('''
DOCUMENT ID: ${doc.id}
DATA:
${doc.data()}
''');
    }

    // ============================================================
    // BÁC SĨ
    // ============================================================

    final doctorSnapshot = await firestore
        .collection('doctors')
        .get();

    buffer.writeln('''
==============================
THÔNG TIN BÁC SĨ
==============================
''');

    for (final doc in doctorSnapshot.docs) {
      buffer.writeln('''
DOCUMENT ID: ${doc.id}
DATA:
${doc.data()}
''');
    }

    // ============================================================
    // DỊCH VỤ
    // ============================================================

    final serviceSnapshot = await firestore
        .collection('services')
        .get();

    buffer.writeln('''
==============================
DỊCH VỤ BỆNH VIỆN
==============================
''');

    for (final doc in serviceSnapshot.docs) {
      buffer.writeln('''
DOCUMENT ID: ${doc.id}
DATA:
${doc.data()}
''');
    }

    return buffer.toString();
  }

  // ============================================================
  // XÓA LỊCH SỬ CHAT
  // ============================================================

  void clearMessages() {
    if (messages.length > 1) {
      messages.removeRange(
        1,
        messages.length,
      );

      notifyListeners();
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }
}