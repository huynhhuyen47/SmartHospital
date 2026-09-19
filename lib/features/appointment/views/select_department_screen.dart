import 'package:flutter/material.dart';
import 'package:smarthospital/shared/theme/app_colors.dart';
import '../../../data/mock/department_mock_data.dart';

class SelectDepartmentScreen extends StatefulWidget {
  const SelectDepartmentScreen({super.key});

  @override
  State<SelectDepartmentScreen> createState() => _SelectDepartmentScreenState();
}

class _SelectDepartmentScreenState extends State<SelectDepartmentScreen> {
  List<Map<String, String>> _displayedDepartments = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _displayedDepartments = List.from(DepartmentMockData.departments);
  }

  void _filterDepartments(String query) {
    setState(() {
      _displayedDepartments = DepartmentMockData.departments.where((dept) {
        final name = dept['name']?.toLowerCase() ?? '';
        final desc = dept['description']?.toLowerCase() ?? '';
        return name.contains(query.toLowerCase()) || desc.contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Thanh gạch ngang nhỏ trên đỉnh sheet
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header: Icon + Tiêu đề + Nút đóng X
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.medical_services, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    'Chọn chuyên khoa',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.black54),
                onPressed: () => Navigator.pop(context), // Bấm X thoát mà không trả về kết quả
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Ô tìm kiếm chuyên khoa
          TextField(
            controller: _searchController,
            onChanged: _filterDepartments,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm chuyên khoa... (VD: "da lie...',
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: AppColors.primary),
              contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Danh sách chuyên khoa
          Expanded(
            child: ListView.separated(
              itemCount: _displayedDepartments.length,
              separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFEEEEEE)),
              itemBuilder: (context, index) {
                final dept = _displayedDepartments[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                  title: Text(
                    dept['name'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  subtitle: Text(
                    (dept['description'] ?? '').toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                    onTap: () {
                      final dept = DepartmentMockData.departments[index];
                      // Trả về cả tên Chuyên khoa và Phòng khám cho màn hình chính
                      Navigator.pop(context, {
                        'name': dept['name'],
                        'clinicRoom': dept['clinicRoom'],
                      });
                    }
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}