import 'package:flutter/material.dart';
import '../../../app/routes.dart';

class HomeHeader extends StatelessWidget implements PreferredSizeWidget {
  final String userName;

  const HomeHeader({
    super.key,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      centerTitle: false,
      titleSpacing: NavigationToolbar.kMiddleSpacing,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BỆNH VIỆN BẠCH MAI',
            style: TextStyle(
              color: Color(0xFF008542),
              fontWeight: FontWeight.bold,
              fontSize: 18,
              height: 1.5,
            ),
          ),
          Text(
            'XIN CHÀO: ${userName.toUpperCase()}',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none, color: Color(0xFF008542)),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.notification),
        ),
        IconButton(
          icon: const Icon(Icons.qr_code_scanner, color: Color(0xFF008542)),
          onPressed: () {},
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}