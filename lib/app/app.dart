import 'package:flutter/material.dart';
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
      initialRoute: AppRoutes.main,//profile,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
