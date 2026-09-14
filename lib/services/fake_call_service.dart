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

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        onNotificationTap(response.payload);
      },
    );

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    // Android 13+ ต้องขอสิทธิ์แจ้งเตือนก่อนถึงจะยิงได้
    await androidImpl?.requestNotificationsPermission();
    // ต้องใช้ exact alarm เพื่อให้เวลาที่ตั้งไว้ตรงเป๊ะ
    await androidImpl?.requestExactAlarmsPermission();
  }

  /// ตั้งเวลาให้สายเรียกเข้าจำลองดังขึ้นหลังจาก [delay]
  Future<void> scheduleFakeCall({
    required Duration delay,
    required String callerName,
  }) async {
    final scheduledDate = tz.TZDateTime.now(tz.local).add(delay);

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

    await _plugin.zonedSchedule(
      0,
      'สายเรียกเข้า',
      callerName,
      scheduledDate,
      details,
      // alarmClock คือโหมดที่ Android รับประกันความแม่นยำสูงสุด
      // (เหมือนตั้งนาฬิกาปลุก) ต่างจาก exactAllowWhileIdle ที่บางเครื่อง/
      // บาง emulator อาจหน่วงหรือไม่ยิงเลยถ้าดีเลย์สั้นมาก
      androidScheduleMode: AndroidScheduleMode.alarmClock,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: callerName,
    );
  }

  Future<void> cancelAll() => _plugin.cancelAll();
}
