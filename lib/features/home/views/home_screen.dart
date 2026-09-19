import 'package:flutter/material.dart';
import 'package:smarthospital/shared/theme/app_colors.dart';
import '../../../app/routes.dart';
import '../../appointment/widgets/department_card.dart';
import '../controllers/home_controller.dart';
import '../widgets/emergency_button.dart';
import '../widgets/home_header.dart';
import '../widgets/news_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HomeController();
    _controller.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F8),
      appBar: const HomeHeader(userName: 'NGUYỄN VĂN A'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Grid Menu 6 chức năng
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                DepartmentCard(
                  title: 'Quy trình\nkhám bệnh',
                  icon: Icons.add_box_outlined,
                  onTap: () {},
                ),
                DepartmentCard(
                  title: 'Kết quả\nkhám bệnh',
                  icon: Icons.assignment_outlined,
                  onTap: () {},
                ),
                DepartmentCard(
                  title: 'Đăng nhập\nKIOSK',
                  icon: Icons.qr_code_2_outlined,
                  onTap: () {},
                ),
                DepartmentCard(
                  title: 'Đặt lịch\nkhám bệnh',
                  icon: Icons.calendar_today,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.selectPatient),
                ),
                DepartmentCard(
                  title: 'Văn bản\nchờ ký',
                  icon: Icons.edit_note,
                  onTap: () {},
                ),
                DepartmentCard(
                  title: 'Chức năng\nkhác',
                  icon: Icons.menu,
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 2. Thay thế vùng Banner bằng Nút CẤP CỨU 115 nổi bật
            SizedBox(
              width: double.infinity,
              height: 56,
              child: EmergencyButton(
                onPressed: () {
                  // Xử lý sự kiện khi bấm nút Cấp cứu (ví dụ: gọi điện thoại 115)
                },
              ),
            ),
            const SizedBox(height: 24),

            // 3. Tiêu đề danh sách Bài viết nổi bật
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Bài viết nổi bật',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: AppColors.primary),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 8),

            // 4. Danh sách bài viết
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _controller.newsList.length,
              itemBuilder: (context, index) {
                final news = _controller.newsList[index];
                return NewsCard(
                  title: news['title']!,
                  description: news['description']!,
                  time: news['time']!,
                  imageUrl: news['imageUrl']!,
                  onTap: () {},
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}