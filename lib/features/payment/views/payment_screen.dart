import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../app/routes.dart';
import '../../../models/appointment_model.dart';
import '../../../services/notifications/notification_service.dart';
import '../../../services/payment/vietqr_service.dart';
import '../../../shared/theme/app_colors.dart';
import '../../appointment/controllers/appointment_controller.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final appointmentController = AppointmentController();
    final args = ModalRoute.of(context)?.settings.arguments;
    
    AppointmentModel appointment;
    if (args is AppointmentModel) {
      appointment = args;
    } else {
      final now = DateTime.now();
      final fee = 300000.0;
      appointment = AppointmentModel(
        appointmentId: 'AP${now.millisecondsSinceEpoch.toString().substring(7)}',
        treatmentCode: 'BV24130004',
        patientId: 'P24130004',
        patientName: appointmentController.patientName.isNotEmpty ? appointmentController.patientName : 'Trang Hải An',
        doctorId: 'DOC01',
        doctorName: appointmentController.selectedDoctor != null && appointmentController.selectedDoctor!.isNotEmpty 
            ? appointmentController.selectedDoctor! 
            : 'BS. Nguyễn Văn A',
        department: appointmentController.selectedDepartment ?? 'Khoa Tim Mạch',
        dateTime: now,
        fee: fee,
        status: 'Chờ thanh toán',
        symptoms: appointmentController.displaySymptom,
      );
    }

    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'VNĐ');
    final formattedFee = formatter.format(appointment.fee);
    final qrUrl = VietQrService.generateQrUrl(
      bankId: 'MB',
      accountNo: '0332282952',
      accountName: 'TRANG HAI AN',
      amount: appointment.fee,
      addInfo: '${appointment.treatmentCode} ${appointment.patientName}',
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Thanh Toán Viện Phí VietQR',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'Quét mã VietQR để thanh toán',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Số tiền: $formattedFee',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primaryLight, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.network(
                      qrUrl,
                      height: 220,
                      width: 220,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 220,
                        width: 220,
                        color: Colors.grey.shade100,
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.qr_code_2, size: 80, color: AppColors.primary),
                            SizedBox(height: 8),
                            Text('Mã VietQR Demo', style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildDetailRow('Bệnh viện:', 'Bệnh viện SmartHospital'),
                  _buildDetailRow('Bệnh nhân:', appointment.patientName),
                  _buildDetailRow('Chuyên khoa:', appointment.department),
                  _buildDetailRow('Ngân hàng:', 'MBBank (MB)'),
                  _buildDetailRow('Số tài khoản:', '0332282952'),
                  _buildDetailRow('Chủ tài khoản:', 'TRANG HAI AN'),
                  _buildDetailRow('Nội dung chuyển:', '${appointment.treatmentCode} ${appointment.patientName}'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 2,
                ),
                onPressed: _isProcessing
                    ? null
                    : () async {
                        setState(() {
                          _isProcessing = true;
                        });

                        // Gửi thông báo cục bộ qua NotificationService của Huyền
                        try {
                          final dynamic notiService = NotificationService();
                          notiService.showNotification(
                            id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                            title: 'Thanh toán thành công!',
                            body: 'Vé khám bệnh của bệnh nhân ${appointment.patientName} đã sẵn sàng.',
                          );
                        } catch (_) {}

                        if (!mounted) return;
                        final paidAppointment = AppointmentModel(
                          appointmentId: appointment.appointmentId,
                          treatmentCode: appointment.treatmentCode,
                          patientId: appointment.patientId,
                          patientName: appointment.patientName,
                          doctorId: appointment.doctorId,
                          doctorName: appointment.doctorName,
                          department: appointment.department,
                          dateTime: appointment.dateTime,
                          fee: appointment.fee,
                          status: 'Đã xác nhận',
                          symptoms: appointment.symptoms,
                        );

                        Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.paymentSuccess,
                          arguments: paidAppointment,
                        );
                      },
                child: _isProcessing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Tôi đã chuyển khoản',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

