import 'package:flutter/material.dart';
import 'theme/app_colors.dart';
import 'screens/home_screen.dart';
import 'screens/fake_call_screen.dart';
import 'services/fake_call_service.dart';

/// ใช้ navigatorKey เพื่อเปิดหน้าจอสายเรียกเข้าได้
/// แม้ตอนที่ผู้ใช้แตะแจ้งเตือนจากนอกแอป (ไม่มี BuildContext ปกติให้ใช้)
final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FakeCallService.instance.init(
    onNotificationTap: (payload) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => FakeCallScreen(callerName: payload ?? 'ไม่ทราบชื่อ'),
        ),
      );
    },
  );

  runApp(const IntrovertApp());
}

class IntrovertApp extends StatelessWidget {
  const IntrovertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'พื้นที่พักใจ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.inkDeep,
          background: AppColors.paper,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
