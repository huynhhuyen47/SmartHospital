import 'package:flutter/material.dart';
import '../features/ai_doctor/views/ai_doctor_screen.dart';
import '../features/appointment/views/appointment_confirmation_screen.dart';
import '../features/appointment/views/appointment_screen.dart';
import '../features/appointment/views/select_date_screen.dart';
import '../features/appointment/views/select_department_screen.dart';
import '../features/appointment/views/select_doctor_screen.dart';
import '../features/appointment/views/select_patient_screen.dart';
import '../features/appointment/views/select_time_screen.dart';
import '../features/auth/views/login_screen.dart';
import '../features/auth/views/register_screen.dart';
import '../features/home/views/home_screen.dart';
import '../features/maps/views/maps_screen.dart';
import '../features/notification/views/notification_screen.dart';
import '../features/appointment/views/appointment_ticket_screen.dart';
import '../features/payment/views/my_appointments_screen.dart';
import '../features/payment/views/payment_screen.dart';
import '../features/payment/views/payment_success_screen.dart';
import '../features/profile/views/profile_screen.dart';
import '../shared/layouts/main_navigation_shell.dart';

class AppRoutes {
  static const String main = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String appointment = '/appointment';
  static const String selectPatient = '/select-patient';
  static const String selectDepartment = '/select-department';
  static const String selectDoctor = '/select-doctor';
  static const String selectDate = '/select-date';
  static const String selectTime = '/select-time';
  static const String appointmentConfirmation = '/appointment-confirmation';
  static const String payment = '/payment';
  static const String paymentSuccess = '/payment-success';
  static const String appointmentTicket = '/appointment-ticket';
  static const String myAppointments = '/my-appointments';
  static const String maps = '/maps';
  static const String notification = '/notification';
  static const String aiDoctor = '/ai-doctor';
  static const String profile = '/profile';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case main:
        return MaterialPageRoute(settings: settings, builder: (_) => const MainNavigationShell());
      case login:
        return MaterialPageRoute(settings: settings, builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(settings: settings, builder: (_) => const RegisterScreen());
      case home:
        return MaterialPageRoute(settings: settings, builder: (_) => const HomeScreen());
      case appointment:
        return MaterialPageRoute(settings: settings, builder: (_) => const AppointmentScreen());
      case selectPatient:
        return MaterialPageRoute(settings: settings, builder: (_) => const SelectPatientScreen());
      case selectDepartment:
        return MaterialPageRoute(settings: settings, builder: (_) => const SelectDepartmentScreen());
      case selectDoctor:
        return MaterialPageRoute(settings: settings, builder: (_) => const SelectDoctorScreen());
      case selectDate:
        return MaterialPageRoute(settings: settings, builder: (_) => const SelectDateScreen());
      case selectTime:
        return MaterialPageRoute(settings: settings, builder: (_) => const SelectTimeScreen());
      case appointmentConfirmation:
        return MaterialPageRoute(settings: settings, builder: (_) => const AppointmentConfirmationScreen());
      case payment:
        return MaterialPageRoute(settings: settings, builder: (_) => const PaymentScreen());
      case paymentSuccess:
        return MaterialPageRoute(settings: settings, builder: (_) => const PaymentSuccessScreen());
      case appointmentTicket:
        return MaterialPageRoute(settings: settings, builder: (_) => const AppointmentTicketScreen());
      case myAppointments:
        return MaterialPageRoute(settings: settings, builder: (_) => const MyAppointmentsScreen());
      case maps:
        return MaterialPageRoute(settings: settings, builder: (_) => const MapsScreen());
      case notification:
        return MaterialPageRoute(settings: settings, builder: (_) => const NotificationScreen());
      case aiDoctor:
        return MaterialPageRoute(settings: settings, builder: (_) => const AiDoctorScreen());
      case profile:
        return MaterialPageRoute(settings: settings, builder: (_) => const ProfileScreen());
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const Scaffold(
            body: Center(child: Text('Route not found')),
          ),
        );
    }
  }
}
