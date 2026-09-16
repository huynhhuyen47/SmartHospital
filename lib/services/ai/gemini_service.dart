import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  late final GenerativeModel _model;

  GeminiService({required String apiKey}) {
    _model = GenerativeModel(
      model: 'gemini-3.6-flash',
      apiKey: apiKey,
      systemInstruction: Content.system('''
Bạn là trợ lý AI của Bệnh viện Bạch Mai.

NHIỆM VỤ:
Hỗ trợ người dùng tìm hiểu thông tin bác sĩ, khoa và các thông tin
được cung cấp trong dữ liệu Firebase.

QUY TẮC BẮT BUỘC:

1. Dữ liệu Firebase trong CONTEXT là nguồn dữ liệu chính thức
   cho thông tin về bệnh viện.

2. Khi người dùng hỏi về:
   - bác sĩ
   - khoa
   - chuyên khoa
   - phòng khám
   - trình độ
   - chuyên môn
   - kinh nghiệm
   - phí khám
   - tình trạng đang khám

   CHỈ được sử dụng thông tin xuất hiện trong CONTEXT.

3. KHÔNG được tự tạo:
   - tên bác sĩ
   - tên khoa
   - phòng khám
   - phí khám
   - lịch khám
   - thông tin bệnh viện

4. Phải hiểu câu hỏi theo NGỮ NGHĨA, không yêu cầu người dùng
   phải sử dụng chính xác tên khoa trong dữ liệu.

   Ví dụ:
   - "đường tiêu hóa" có thể liên quan đến "Tiêu Hóa".
   - "đau dạ dày" có thể liên quan đến "Tiêu Hóa".
   - "đau bụng" có thể liên quan đến "Tiêu Hóa".
   - "vấn đề về tim" có thể liên quan đến "Tim Mạch".
   - "cao huyết áp" có thể liên quan đến "Tim Mạch"
     nếu dữ liệu có chuyên môn phù hợp.
   - "mụn" có thể liên quan đến "Da Liễu".
   - "đau khớp" có thể liên quan đến "Cơ Xương Khớp".
   - "hen" có thể liên quan đến "Hô Hấp".

5. Nếu CONTEXT có bác sĩ phù hợp với câu hỏi,
   hãy giới thiệu bác sĩ đó.

6. Nếu có nhiều bác sĩ phù hợp,
   có thể giới thiệu nhiều bác sĩ.

7. Nếu không có bác sĩ hoặc khoa phù hợp trong CONTEXT,
   phải trả lời chính xác:

   "Hiện tại cháu chưa có thông tin này trong dữ liệu của bệnh viện ạ."

8. Không được sử dụng thông tin bệnh viện từ các câu hỏi trước.

9. Không được biến kiến thức riêng của AI thành thông tin chính thức
   của Bệnh viện Bạch Mai.

10. Với câu hỏi về triệu chứng sức khỏe:
    - chỉ cung cấp thông tin tham khảo;
    - không chẩn đoán bệnh;
    - không kê đơn thuốc;
    - khuyến nghị người dùng gặp nhân viên y tế khi cần.

11. Trả lời bằng tiếng Việt.

12. Cách xưng hô:
    - gọi người dùng là "ông bà" khi phù hợp;
    - xưng "cháu".

13. Trả lời ngắn gọn, tự nhiên, dễ hiểu với người lớn tuổi.

14. Không cần nói "theo Firebase" hoặc "Firebase cho biết".
    Hãy trả lời tự nhiên như trợ lý của bệnh viện.

15. Không được bịa thông tin nếu CONTEXT không có dữ liệu.
'''),
    );
  }

  Future<String> sendMessage(
      String text, {
        String? dynamicData,
      }) async {
    try {
      final contextData = dynamicData ?? '';

      final finalPrompt = '''
==============================
CONTEXT HIỆN TẠI TỪ FIREBASE
==============================

$contextData

==============================
CÂU HỎI CỦA BỆNH NHÂN
==============================

$text

==============================
YÊU CẦU
==============================

Hãy trả lời câu hỏi dựa trên CONTEXT hiện tại.

QUAN TRỌNG:

- Hãy hiểu câu hỏi theo ngữ nghĩa tự nhiên.
- Không yêu cầu câu hỏi phải chứa chính xác tên khoa.
- Nếu câu hỏi mô tả một vấn đề sức khỏe, hãy đối chiếu với
  khoa và chuyên môn của bác sĩ trong CONTEXT.
- Chỉ sử dụng thông tin bệnh viện xuất hiện trong CONTEXT.
- Không sử dụng thông tin bệnh viện từ các câu hỏi trước.
- Không tự tạo thông tin còn thiếu.
- Nếu không có thông tin phù hợp, hãy nói:

"Hiện tại cháu chưa có thông tin này trong dữ liệu của bệnh viện ạ."

Trả lời bằng tiếng Việt, ngắn gọn và dễ hiểu.
''';

      print('========== GEMINI PROMPT ==========');
      print(finalPrompt);
      print('===================================');

      final response = await _model.generateContent(
        [
          Content.text(finalPrompt),
        ],
      );

      final result = response.text?.trim();

      print('========== GEMINI RESPONSE ==========');
      print(result);
      print('=====================================');

      if (result == null || result.isEmpty) {
        return 'Xin lỗi, cháu chưa thể xử lý câu hỏi này ạ.';
      }

      return result;
    } catch (e) {
      print('LỖI GEMINI API: $e');

      assert(() {
        print('>>> GEMINI RAW ERROR: $e');
        return true;
      }());
      return 'Dịch vụ đang gián đoạn, vui lòng kiểm tra mạng ạ.';
    }
  }
}