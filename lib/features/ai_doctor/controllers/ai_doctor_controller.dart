import 'package:flutter/material.dart';

import '../../../models/chat_message_model.dart';
import '../../../services/ai/gemini_service.dart';
import '../../../data/repositories/hospital_repository.dart';

class AiDoctorController extends ChangeNotifier {
  final GeminiService _geminiService;
  final HospitalRepository _repository = HospitalRepository();

  AiDoctorController({
    required GeminiService geminiService,
  }) : _geminiService = geminiService;

  final List<ChatMessage> messages = [
    ChatMessage(
      text: '''
👋 Xin chào! Tôi là trợ lý AI của Smart Hospital.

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
    if (text.trim().isEmpty || isTyping) return;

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

      final dynamicContext = await _repository.buildContext(question);

      debugPrint('========== FIREBASE CONTEXT ==========');
      debugPrint(dynamicContext);
      debugPrint('======================================');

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
      debugPrint('LỖI CONTROLLER: $e');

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