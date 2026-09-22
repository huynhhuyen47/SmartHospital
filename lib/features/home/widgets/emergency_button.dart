import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const EmergencyButton({Key? key, this.onPressed}) : super(key: key);

  Future<void> _makeEmergencyCall() async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: '115',
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      // Thông báo cho người dùng khi chạy trên Web/máy tính
      debugPrint('Không thể thực hiện cuộc gọi trên thiết bị này.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed ?? _makeEmergencyCall,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red.shade600,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      icon: const Icon(Icons.phone_in_talk, color: Colors.white),
      label: const Text('CẤP CỨU 115', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }
}