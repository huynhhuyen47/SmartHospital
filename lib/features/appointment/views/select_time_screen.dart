import 'package:flutter/material.dart';
import 'package:smarthospital/shared/theme/app_colors.dart';
import '../controllers/appointment_controller.dart';
import '../widgets/time_slot.dart';

class SelectTimeScreen extends StatefulWidget {
  const SelectTimeScreen({super.key});

  @override
  State<SelectTimeScreen> createState() => _SelectTimeScreenState();
}

class _SelectTimeScreenState extends State<SelectTimeScreen> {
  static const List<String> morningSlots = ['06:45', '07:00', '07:15', '07:30'];
  static const List<String> afternoonSlots = ['13:30', '13:45', '14:00', '14:15'];

  void _onSelectSlot(String time) {
    final controller = AppointmentController();
    controller.setDateTime(
      date: controller.selectedDate ?? '',
      time: time,
      clinicRoom: controller.selectedClinicRoom,
    );
    Navigator.pop(context, time);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppointmentController();

    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.access_time, color: Colors.white, size: 22),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Chọn giờ khám',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Ngày: ${controller.displayDate}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(title: 'Buổi sáng', icon: Icons.wb_sunny_outlined, color: Colors.orange),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: morningSlots.map((time) {
                      return TimeSlot(
                        time: time,
                        isSelected: controller.selectedTime == time,
                        onTap: () => _onSelectSlot(time),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  _buildSectionTitle(title: 'Buổi chiều', icon: Icons.wb_twilight, color: Colors.blue),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: afternoonSlots.map((time) {
                      return TimeSlot(
                        time: time,
                        isSelected: controller.selectedTime == time,
                        onTap: () => _onSelectSlot(time),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle({required String title, required IconData icon, required Color color}) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 6),
        Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}