import 'package:flutter/material.dart';
import 'theme/app_colors.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const IntrovertApp());
}

class IntrovertApp extends StatelessWidget {
  const IntrovertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
