import 'package:flutter/material.dart';
import 'package:smarthospital/shared/theme/app_colors.dart';

class BookingStepper extends StatelessWidget {
  final int currentStep; // 1, 2, 3, hoặc 4

  const BookingStepper({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            children: [
              _buildCircle(step: 1),
              _buildLine(fromStep: 1),
              _buildCircle(step: 2),
              _buildLine(fromStep: 2),
              _buildCircle(step: 3),
              _buildLine(fromStep: 3),
              _buildCircle(step: 4),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Thành viên', style: TextStyle(fontSize: 12)),
              Text('Phương thức', style: TextStyle(fontSize: 12)),
              Text('Lịch khám', style: TextStyle(fontSize: 12)),
              Text('Xác nhận', style: TextStyle(fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCircle({required int step}) {
    final bool isCompleted = step < currentStep;
    final bool isActive = step == currentStep;

    if (isCompleted) {
      return Container(
        width: 28, height: 28,
        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
        child: const Icon(Icons.check, color: Colors.white, size: 16),
      );
    }
    return Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : Colors.grey.shade300,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$step',
          style: TextStyle(color: isActive ? Colors.white : Colors.grey[600], fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildLine({required int fromStep}) {
    final bool isCompleted = fromStep < currentStep;
    return Expanded(
      child: Container(
        height: 2,
        color: isCompleted ? AppColors.primary : Colors.grey.shade300,
      ),
    );
  }
}