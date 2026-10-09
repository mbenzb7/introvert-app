import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'theme/app_colors.dart';
import 'theme/theme_controller.dart';
import 'screens/home_screen.dart';
import 'screens/fake_call_screen.dart';
import 'services/fake_call_service.dart';
import 'services/app_messenger.dart';
import 'services/sync_service.dart';
import 'services/article_release_service.dart';
import 'services/checkin_reminder_service.dart';
import 'l10n/app_lang.dart' show AppLang;

final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FakeCallService.instance.init(
    onNotificationTap: (payload) {
      // แจ้งเตือนเช็คอิน: แค่เปิดแอป ไม่ต้องขึ้นหน้าโทรเข้า
      if (payload == FakeCallService.checkInPayload) return;
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => FakeCallScreen(callerName: payload ?? 'ไม่ทราบชื่อ'),
        ),
      );
    },
  );

  await ThemeController.instance.load();
  await AppLang.instance.load();
  await ArticleReleaseService.instance.load();
  CheckInReminderService.instance.refresh();

  // แอปถูกปลุกด้วยสายเข้า (เช่น จอดับ/แอปถูกปิด): เปิดหน้าสายเข้าทันทีหลังเฟรมแรก
  final coldCaller = await FakeCallService.instance.launchedByCall();

  runApp(const IntrovertApp());

  if (coldCaller != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => FakeCallScreen(callerName: coldCaller),
        ),
      );
    });
  }
}

class IntrovertApp extends StatefulWidget {
  const IntrovertApp({super.key});

  @override
  State<IntrovertApp> createState() => _IntrovertAppState();
}

class _IntrovertAppState extends State<IntrovertApp>
    with WidgetsBindingObserver {
  final _theme = ThemeController.instance;
  final _lang = AppLang.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _theme.addListener(_onThemeChanged);
    _lang.addListener(_onThemeChanged);
    _lang.addListener(CheckInReminderService.instance.refresh);
    SyncService.instance.start();
  }

  @override
  void dispose() {
    _theme.removeListener(_onThemeChanged);
    _lang.removeListener(_onThemeChanged);
    _lang.removeListener(CheckInReminderService.instance.refresh);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => _theme.refreshFromSystem();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // กลับเข้าแอป: ดึงข้อมูลล่าสุด / ออกจากแอป: ส่งการเปลี่ยนแปลงขึ้น cloud
    if (state == AppLifecycleState.paused) {
      SyncService.instance.syncNow();
      CheckInReminderService.instance.refresh();
    } else if (state == AppLifecycleState.resumed) {
      SyncService.instance.syncIfDue();
      CheckInReminderService.instance.refresh();
    }
  }

  /// สีทั้งแอปอ่านจาก AppColors (ไม่ได้ผูกกับ Theme.of) จึงต้องสั่งให้ทุก widget
  /// สร้างใหม่หลังสลับธีม
  void _onThemeChanged() {
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      void rebuild(Element el) {
        el.markNeedsBuild();
        el.visitChildren(rebuild);
      }

      WidgetsBinding.instance.rootElement?.visitChildren(rebuild);
    });
  }

  @override
  Widget build(BuildContext context) {
    final brightness = _theme.brightness;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.berry,
      brightness: brightness,
    ).copyWith(
      surface: AppColors.paper,
      primary: AppColors.berry,
    );
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: appMessengerKey,
      title: 'Introverter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: brightness,
        scaffoldBackgroundColor: AppColors.paper,
        colorScheme: scheme,
      ),
      home: const HomeScreen(),
    );
  }
}
