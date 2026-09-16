import 'package:flutter/material.dart';
import '../../../shared/theme/app_colors.dart';

class Disclaimer extends StatelessWidget {
  const Disclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFE082), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: Color(0xFFF57F17), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'AI chỉ mang tính tham khảo. Vui lòng tham khảo ý kiến bác sĩ để được chẩn đoán chính xác.',
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.brown[700],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
