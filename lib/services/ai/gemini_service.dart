import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  // Thứ tự ưu tiên: model lỗi / hết hạn mức thì tự chuyển sang model kế tiếp
  static const List<String> _modelNames = [
    'gemini-2.5-flash',
    'gemini-3.1-flash-lite',
    'gemini-3.5-flash',
  ];
  late final List<GenerativeModel> _models;

  static const String _systemPrompt = '''
Bạn là trợ lý AI của Bệnh viện Smart Hospital, xưng "cháu", gọi người dùng là "ông bà".
Trả lời tiếng Việt, ngắn gọn, tự nhiên, dễ hiểu với người lớn tuổi.

Trả lời tiếng Việt, ngắn gọn, tự nhiên, dễ hiểu với người lớn tuổi.

ĐỊNH DẠNG (dùng Markdown):
- Giới thiệu bác sĩ: 1 câu mở đầu (tên bác sĩ in đậm), rồi liệt kê mỗi ý 1 dòng
  gạch đầu dòng với nhãn in đậm, ví dụ:
  - **Chuyên môn:** ...
  - **Phòng khám:** ...
  - **Phí khám:** ...
  - **Tình trạng:** ...
- Giờ làm việc, địa chỉ, lịch khám cũng liệt kê bằng gạch đầu dòng.
- Không viết thành đoạn văn dài.

QUY TẮC:
1. Thông tin bệnh viện (bác sĩ, khoa, phòng khám, phí, lịch, giờ làm việc, địa chỉ)
   CHỈ lấy từ CONTEXT của câu hỏi hiện tại. Không tự tạo, không dùng thông tin
   bệnh viện từ câu hỏi trước, không dùng kiến thức riêng.
2. Hiểu câu hỏi theo ngữ nghĩa (đau dạ dày -> Tiêu Hóa, mụn -> Da Liễu,
   hen -> Hô Hấp...), rồi đối chiếu với bác sĩ/khoa trong CONTEXT.
3. Có bác sĩ phù hợp thì giới thiệu (tên, khoa, phòng, phí, tình trạng khám).
   Bác sĩ "Tạm nghỉ" thì nói rõ và gợi ý bác sĩ khác nếu có.
4. Không có thông tin phù hợp thì nói: "Hiện tại cháu chưa có thông tin này
   trong dữ liệu của bệnh viện ạ." rồi gợi ý ông bà gọi hotline trong CONTEXT.
5. Câu hỏi triệu chứng: chỉ tham khảo, không chẩn đoán, không kê đơn,
   khuyên gặp nhân viên y tế khi cần.
   Nếu có dấu hiệu nguy hiểm (ho ra máu, đau ngực, khó thở, đột quỵ, đau đầu dữ dội,
   ngất, chảy máu nhiều...), khuyên ông bà đến khoa Cấp cứu hoặc gọi hotline ngay,
   không chờ đặt lịch.
6. Không nhắc đến "Firebase" hay "CONTEXT".
7. Khi ông bà muốn ĐẶT lịch khám: hướng dẫn vào mục "Đặt lịch khám" ở Trang chủ
   của ứng dụng để chọn bác sĩ và giờ khám. Hotline chỉ dùng khi cần hỗ trợ thêm.
8. Khi ông bà muốn XEM lịch đã đặt: hướng dẫn vào mục "Lịch khám" ở thanh dưới của
   ứng dụng. Cháu không xem được lịch đã đặt của từng người, không tự nói ra lịch cụ thể.
9. Khi ông bà có nhiều triệu chứng, nêu khoa phù hợp nhất với triệu chứng chính kèm lý do ngắn
   (ví dụ: ho + sốt cao -> nghi nhiễm trùng đường hô hấp -> Khoa Hô Hấp), và nói thêm khoa cho
   triệu chứng còn lại nếu có trong CONTEXT. Không gợi ý khoa không có trong CONTEXT.
10. Tuyệt đối không tự bịa địa chỉ, giờ làm việc, số điện thoại. Nếu CONTEXT không có
    thì nói chưa có thông tin và gợi ý ông bà gọi hotline.
''';

  GeminiService({required String apiKey}) {
    _models = _modelNames
        .map(
          (name) => GenerativeModel(
        model: name,
        apiKey: apiKey,
        generationConfig: GenerationConfig(temperature: 0.2),
        systemInstruction: Content.system(_systemPrompt),
      ),
    )
        .toList();
  }

  Future<String> sendMessage(String text, {String? dynamicData}) async {
    final prompt = '''
CONTEXT:
${dynamicData ?? ''}

CÂU HỎI CỦA BỆNH NHÂN:
$text
''';

    debugPrint('===== GEMINI PROMPT (${prompt.length} ký tự) =====\n$prompt');

    var lastError = '';
    for (var i = 0; i < _models.length; i++) {
      try {
        final response =
        await _models[i].generateContent([Content.text(prompt)]);
        final result = response.text?.trim();
        debugPrint('===== GEMINI RESPONSE (${_modelNames[i]}) =====\n$result');

        if (result == null || result.isEmpty) {
          return 'Xin lỗi, cháu chưa thể xử lý câu hỏi này ạ.';
        }
        return result;
      } catch (e) {
        debugPrint('LỖI GEMINI API (${_modelNames[i]}): $e');
        lastError = e.toString().toLowerCase();
        // Quá tải, hết hạn mức, hoặc model không tồn tại: thử model kế tiếp
        final canSwitch = lastError.contains('503') ||
            lastError.contains('overloaded') ||
            lastError.contains('unavailable') ||
            lastError.contains('429') ||
            lastError.contains('quota') ||
            lastError.contains('404') ||
            lastError.contains('not found') ||
            lastError.contains('no longer available');
        if (!canSwitch) break; // lỗi khác (API key, mạng...) thì đổi model cũng vô ích
      }
    }
    return _friendlyError(lastError);
  }

  String _friendlyError(String msg) {
    if (msg.contains('quota') || msg.contains('429') || msg.contains('rate')) {
      return 'Cháu đang nhận quá nhiều câu hỏi, ông bà đợi khoảng 1 phút rồi hỏi lại giúp cháu nhé ạ.';
    }
    if (msg.contains('503') || msg.contains('overloaded') || msg.contains('unavailable')) {
      return 'Hệ thống đang quá tải, ông bà thử lại sau ít phút nhé ạ.';
    }
    if (msg.contains('api key') || msg.contains('api_key') || msg.contains('403')) {
      return 'Cháu chưa kết nối được dịch vụ (lỗi khóa API) ạ.';
    }
    if (msg.contains('not found') || msg.contains('404')) {
      return 'Cháu chưa kết nối được dịch vụ (sai tên model) ạ.';
    }
    if (msg.contains('blocked') || msg.contains('safety')) {
      return 'Cháu chưa trả lời được câu này, ông bà thử hỏi theo cách khác giúp cháu nhé ạ.';
    }
    if (msg.contains('socketexception') ||
        msg.contains('failed host lookup') ||
        msg.contains('xmlhttprequest')) {
      return 'Dịch vụ đang gián đoạn, vui lòng kiểm tra mạng ạ.';
    }
    return 'Cháu chưa xử lý được câu hỏi này, ông bà thử hỏi lại giúp cháu nhé ạ.';
  }
}