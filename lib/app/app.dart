import 'package:flutter/material.dart';
import 'package:smarthospital/features/ai_doctor/views/ai_doctor_screen.dart';
import '../features/appointment/views/appointment_ticket_screen.dart';
import 'routes.dart';
import 'theme.dart';

class SmartHospitalApp extends StatelessWidget {
  const SmartHospitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Hospital',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.main,
      home: new AppointmentTicketScreen(),
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
