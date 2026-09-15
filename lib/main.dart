import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:smarthospital/services/firebase/firestore_seeder.dart';
import 'app/app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  // 1. Bắt buộc gọi dòng này để Flutter chuẩn bị nền tảng Native trước khi chạy app
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Tải API Key cho Gemini từ file .env
  await dotenv.load(fileName: ".env");

  // 3. Khởi tạo kết nối với Firebase theo đúng project smarthospital-nlu
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // await FirestoreSeeder.seedAllData();

  runApp(const SmartHospitalApp());
}