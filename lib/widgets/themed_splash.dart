import 'package:flutter/material.dart';
import '../constants/app_info.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/theme_controller.dart';

/// หน้า pre-load ที่เปลี่ยนสีตามธีม: แสดงสั้นๆ หลัง splash ของ Android แล้วเฟดเข้าแอป
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child, required this.ready});
  final Widget child;

  /// งานเริ่มต้นเบื้องหลัง (Firebase ฯลฯ) — splash จะไม่หายจนกว่าจะเสร็จ
  final Future<void> ready;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _done = false;

  @override
  void initState() {
    super.initState();
    Future.wait([
      Future<void>.delayed(const Duration(milliseconds: 1100)),
      widget.ready.catchError((Object _) {}),
    ]).then((_) {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        IgnorePointer(
          ignoring: _done,
          child: AnimatedOpacity(
            opacity: _done ? 0 : 1,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOut,
            child: const _SplashView(),
          ),
        ),
      ],
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    final dark = ThemeController.instance.brightness == Brightness.dark;
    return Material(
      color: AppColors.inkDeep,
      child: SizedBox.expand(
        child: Center(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: CustomPaint(
              painter: _MoonPainter(
                moon: AppColors.textOnDark,
                star: dark ? AppColors.gold : AppColors.goldSoft,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            AppInfo.name,
            style: AppTextStyles.greeting
                .copyWith(color: AppColors.textOnDark, fontSize: 24),
          ),
          const SizedBox(height: 4),
          Text(
            AppInfo.tagline,
            style: AppTextStyles.body.copyWith(color: AppColors.textOnDarkMuted),
            textAlign: TextAlign.center,
          ),
        ],
          ),
        ),
      ),
    );
  }
}

/// วาดพระจันทร์เสี้ยว + ดาวดวงเล็ก ให้เหมือนไอคอนแอป
class _MoonPainter extends CustomPainter {
  _MoonPainter({required this.moon, required this.star});
  final Color moon;
  final Color star;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.width / 2;
    final r = size.width * 0.5;
    final cx = c - r * 0.08;
    final cy = c + r * 0.02;
    final outer = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    final r2 = r * 0.82;
    final cut = Path()
      ..addOval(Rect.fromCircle(
          center: Offset(cx + r * 0.42, cy - r * 0.20), radius: r2));
    final crescent = Path.combine(PathOperation.difference, outer, cut);
    canvas.drawPath(crescent, Paint()..color = moon);
    canvas.drawCircle(
      Offset(cx + r * 0.40, cy - r * 0.02),
      r * 0.13,
      Paint()..color = star,
    );
  }

  @override
  bool shouldRepaint(_MoonPainter old) => old.moon != moon || old.star != star;
}
