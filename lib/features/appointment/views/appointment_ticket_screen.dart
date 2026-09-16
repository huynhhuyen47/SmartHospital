import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../models/appointment_model.dart';
import '../../../shared/theme/app_colors.dart';
import '../controllers/appointment_ticket_controller.dart';

class AppointmentTicketScreen extends StatefulWidget {
  const AppointmentTicketScreen({super.key});

  @override
  State<AppointmentTicketScreen> createState() => _AppointmentTicketScreenState();
}

class _AppointmentTicketScreenState extends State<AppointmentTicketScreen> {
  static const Color _green = AppColors.primaryDark;
  // Khởi tạo Controller
  final AppointmentTicketController _controller = AppointmentTicketController();
  int unreadNotifications = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Nạp dữ liệu từ màn hình trước vào Controller
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is AppointmentModel) {
      _controller.initData(args);
    } else {
      _controller.initData(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dùng ListenableBuilder để View tự động lắng nghe Controller
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
            listenable: _controller,
            builder: (context, child) {
              if (_controller.appointment == null) {
                return _buildEmptyState(context);
              }

              final data = _controller.appointment!;

              return Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: Container(
                      color: AppColors.background,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildCodeCard(context, data),
                              const SizedBox(height: 20),
                              _buildPatientCard(data),
                              const SizedBox(height: 20),
                              _buildDoctorCard(data),
                              const SizedBox(height: 20),
                              _buildClinicCard(data),
                              const SizedBox(height: 24),
                              _buildDateTimeRow(data),
                              const SizedBox(height: 20),
                              _buildFeeSessionRow(data),
                              if (data.symptoms.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                _buildSymptomsCard(data),
                              ],
                              const SizedBox(height: 24),
                              _buildCancelButton(context, data),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _green, width: 1.5)),
            child: const Center(child: Icon(Icons.local_hospital, color: _green, size: 24)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BỆNH VIỆN BẠCH MAI', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: _green)),
                Text('LỊCH HẸN ĐÃ ĐĂNG KÝ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _green)),
              ],
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications, color: _green, size: 28),
              if (unreadNotifications > 0)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                    child: Text(unreadNotifications.toString(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          const Icon(Icons.qr_code_scanner, color: _green, size: 28),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Column(
      children: [
        _buildHeader(context),
        Expanded(
          child: Container(
            color: AppColors.background,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_busy, size: 72, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có lịch hẹn nào',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCodeCard(BuildContext context, AppointmentModel data) {    const double buttonWidth = 115.0;
    const double buttonHeight = 34.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Mã: ${data.appointmentId}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(
              width: buttonWidth,
              height: buttonHeight,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(20)),
                child: Text(data.status, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Mã điều trị:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(data.treatmentCode, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              ],
            ),
            SizedBox(
              width: buttonWidth,
              height: buttonHeight,
              child: OutlinedButton.icon(
                onPressed: () => _showBarcodeDialog(context, data.treatmentCode),
                icon: const Icon(Icons.qr_code, size: 15, color: AppColors.primaryDark),
                label: const Text('Barcode', style: TextStyle(color: AppColors.primaryDark, fontSize: 12, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPatientCard(AppointmentModel data) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [Icon(Icons.person, color: _green, size: 18), SizedBox(width: 8), Text('Thông tin bệnh nhân', style: TextStyle(fontWeight: FontWeight.bold, color: _green, fontSize: 14))]),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text('Tên: ${data.patientName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, height: 1.4))),
              const SizedBox(width: 8),
              const Text('Giới tính: Nữ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
          const Text('SĐT: 0932282952', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          const Text('Địa chỉ: .', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildDoctorCard(AppointmentModel data) {
    return Row(
      children: [
        Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
            child: const Icon(Icons.person, color: AppColors.primaryDark, size: 30)
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('BS. ${data.doctorName}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              const SizedBox(height: 4),
              Text('Khám Nội tiêu hóa [Thạc sỹ/BSCKI]', style: TextStyle(color: Colors.grey.shade500, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildClinicCard(AppointmentModel data) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.location_on, color: AppColors.primaryDark, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PK ${data.department} (P.705 Nhà K1)', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                const SizedBox(height: 4),
                Text('Địa chỉ: Phòng 705 - Tầng 7 - Tòa Nhà K1', style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimeRow(AppointmentModel data) {
    return Row(
      children: [
        Expanded(child: _InfoTile(icon: Icons.calendar_today, label: 'Ngày khám', value: DateFormat('dd/MM/yyyy').format(data.dateTime), iconColor: AppColors.primaryDark)),
        const SizedBox(width: 16),
        Expanded(child: _InfoTile(icon: Icons.access_time, label: 'Giờ khám', value: DateFormat('HH:mm').format(data.dateTime), iconColor: Colors.grey)),
      ],
    );
  }

  Widget _buildFeeSessionRow(AppointmentModel data) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'VNĐ');
    return Row(
      children: [
        Expanded(child: _InfoTile(icon: Icons.credit_card, label: 'Phí khám', value: formatter.format(data.fee), iconColor: AppColors.primaryDark)),
        const SizedBox(width: 16),
        const Expanded(child: _InfoTile(icon: Icons.wb_sunny_outlined, label: 'Loại ca', value: 'Sáng', iconColor: Colors.grey)),
      ],
    );
  }

  Widget _buildSymptomsCard(AppointmentModel data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE082), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.medical_information, color: Colors.orange, size: 18),
              SizedBox(width: 8),
              Text('Triệu chứng', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 12),
          Text(data.symptoms, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildCancelButton(BuildContext context, AppointmentModel data) {
    // Nút hủy UI lấy trạng thái từ Controller
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _controller.isCancelling ? null : () => _showCancelDialog(context, data.appointmentId),
        icon: _controller.isCancelling
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
        )
            : const Icon(Icons.cancel, color: Colors.white, size: 20),
        label: Text(
          _controller.isCancelling ? 'Đang hủy...' : 'Hủy lịch hẹn',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: Colors.grey.shade400,
          disabledForegroundColor: Colors.white,
          backgroundColor: AppColors.danger,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 0,
        ),
      ),
    );
  }

  void _showCancelDialog(BuildContext context, String appointmentId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        title: const Text('Xác nhận hủy lịch hẹn', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black87)),
        content: Text(
          'Bạn có chắc chắn muốn hủy lịch hẹn $appointmentId?\n\nLịch hẹn sẽ không thể khôi phục sau khi hủy.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        actionsPadding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy', style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // Đóng popup (dùng đúng context của dialog)

              // Gọi logic từ Controller
              bool success = await _controller.cancelAppointment();

              if (success && mounted) {
                _showSuccessSnackbar();
                // Không cần Navigator.pop nữa — build() sẽ tự chuyển sang trạng thái "chưa có lịch hẹn"
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Xác nhận hủy', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  void _showSuccessSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(12)),
          child: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Thành công', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
                    SizedBox(height: 4),
                    Text('Hủy lịch hẹn thành công!', style: TextStyle(fontSize: 13, color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
        ),
        margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height - 180, left: 16, right: 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showBarcodeDialog(BuildContext context, String code) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Mã điều trị của bạn', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _green)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200, width: 2),
                ),
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: QrImageView(data: code, version: QrVersions.auto, backgroundColor: Colors.white),
                ),
              ),
              const SizedBox(height: 24),
              Text(code, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 3.0)),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context,true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text('Đóng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  const _InfoTile({required this.icon, required this.label, required this.value, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.bold))
        ]),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
      ],
    );
  }
}