import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// จัดการการตั้งเวลาแจ้งเตือน "สายเรียกเข้าจำลอง"
/// เมื่อผู้ใช้แตะแจ้งเตือน จะเปิดหน้าจอ FakeCallScreen ขึ้นมา
class FakeCallService {
  FakeCallService._();
  static final FakeCallService instance = FakeCallService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// เรียกครั้งเดียวตอนแอปเริ่มทำงาน (ใน main())
  Future<void> init({
    required void Function(String? payload) onNotificationTap,
  }) async {
    tz_data.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    final initialized = await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        debugPrint('FAKECALL_DEBUG: แตะแจ้งเตือน payload=${response.payload}');
        onNotificationTap(response.payload);
      },
    );
    debugPrint('FAKECALL_DEBUG: plugin.initialize สำเร็จ = $initialized');

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    debugPrint('FAKECALL_DEBUG: androidImpl = $androidImpl');

    // Android 13+ ต้องขอสิทธิ์แจ้งเตือนก่อนถึงจะยิงได้
    final notifGranted = await androidImpl?.requestNotificationsPermission();
    debugPrint('FAKECALL_DEBUG: notification permission granted = $notifGranted');

    // ต้องใช้ exact alarm เพื่อให้เวลาที่ตั้งไว้ตรงเป๊ะ
    final alarmGranted = await androidImpl?.requestExactAlarmsPermission();
    debugPrint('FAKECALL_DEBUG: exact alarm permission granted = $alarmGranted');
  }

  /// แจ้งเตือนทดสอบแบบยิงทันที ไม่ผ่านการตั้งเวลาเลย
  /// ใช้เพื่อแยกปัญหาว่าฝั่งแจ้งเตือนพื้นฐานทำงานหรือไม่
  Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'fake_call_channel',
      'สายเรียกเข้าจำลอง',
      channelDescription: 'แจ้งเตือนสำหรับฟีเจอร์โทรปลอม',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.call,
      visibility: NotificationVisibility.public,
    );
    const details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.show(999, 'ทดสอบแจ้งเตือน', 'ถ้าเห็นข้อความนี้ แปลว่าระบบแจ้งเตือนพื้นฐานทำงาน', details);
      debugPrint('FAKECALL_DEBUG: showTestNotification เรียกสำเร็จ ไม่มี exception');
    } catch (e, st) {
      debugPrint('FAKECALL_DEBUG: showTestNotification error: $e');
      debugPrint('$st');
      rethrow;
    }
  }

  /// ตั้งเวลาให้สายเรียกเข้าจำลองดังขึ้นหลังจาก [delay]
  Future<void> scheduleFakeCall({
    required Duration delay,
    required String callerName,
  }) async {
    final scheduledDate = tz.TZDateTime.now(tz.local).add(delay);
    debugPrint('FAKECALL_DEBUG: ตั้งเวลาไว้ที่ $scheduledDate (ตอนนี้คือ ${tz.TZDateTime.now(tz.local)})');

    const androidDetails = AndroidNotificationDetails(
      'fake_call_channel',
      'สายเรียกเข้าจำลอง',
      channelDescription: 'แจ้งเตือนสำหรับฟีเจอร์โทรปลอม',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.call,
      visibility: NotificationVisibility.public,
    );

    const details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.zonedSchedule(
        0,
        'สายเรียกเข้า',
        callerName,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.alarmClock,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: callerName,
      );
      debugPrint('FAKECALL_DEBUG: zonedSchedule เรียกสำเร็จ ไม่มี exception');
    } catch (e, st) {
      debugPrint('FAKECALL_DEBUG: zonedSchedule error: $e');
      debugPrint('$st');
      rethrow;
    }
  }

  Future<void> cancelAll() => _plugin.cancelAll();
}
