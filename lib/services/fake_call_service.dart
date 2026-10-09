import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class FakeCallService {
  FakeCallService._();
  static final FakeCallService instance = FakeCallService._();

  static const _system = MethodChannel('introverter/system');

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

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

    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();
  }

  /// ถ้าแอปถูกเปิดขึ้นมาจากแจ้งเตือนสายเข้า (ตอนแอปปิดอยู่/จอดับ) คืนชื่อผู้โทร
  Future<String?> launchedByCall() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return null;
    final payload = details?.notificationResponse?.payload;
    if (payload == null || payload == checkInPayload) return null;
    return payload;
  }

  /// เครื่อง Android 14+ ต้องเปิดสิทธิ์แจ้งเตือนเต็มจอ สายจึงจะเด้งขึ้นตอนจอดับ
  Future<bool> canUseFullScreenIntent() async {
    try {
      return await _system.invokeMethod<bool>('canUseFullScreenIntent') ?? true;
    } catch (_) {
      return true;
    }
  }

  /// เลิกให้แอปแสดงเหนือ Lock Screen (เรียกเมื่อจบสายปลอม)
  Future<void> endCallMode() async {
    try {
      await _system.invokeMethod('endCallMode');
    } catch (_) {}
  }

  Future<void> openFullScreenIntentSettings() async {
    try {
      await _system.invokeMethod('openFullScreenIntentSettings');
    } catch (_) {}
  }

  /// ปิดแจ้งเตือนสายเข้า (เรียกเมื่อรับ/วางสาย)
  Future<void> cancelFakeCall() => _plugin.cancel(0);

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
      ongoing: true,
      autoCancel: false,
      ticker: 'สายเรียกเข้า',
      timeoutAfter: 120000,
      visibility: NotificationVisibility.public,
    );

    const details = NotificationDetails(android: androidDetails);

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
  }

  // ---------------- แจ้งเตือนเช็คอินรายวัน ----------------

  static const String checkInPayload = 'checkin_reminder';
  static const int _reminderBaseId = 100;
  static const int reminderSlots = 14;

  /// ตั้งแจ้งเตือนเช็คอินล่วงหน้าหลายวัน (แทนที่ของเดิมทั้งหมด)
  /// [messages] = รายการ (หัวข้อ, ข้อความ) สลับใช้ไปเรื่อยๆ
  Future<void> scheduleCheckInReminders(
    List<DateTime> times,
    List<(String, String)> messages,
  ) async {
    await cancelCheckInReminders();
    if (messages.isEmpty) return;

    const androidDetails = AndroidNotificationDetails(
      'checkin_reminder_channel',
      'เตือนเช็คอิน',
      channelDescription: 'เตือนให้เช็คอินรายวัน',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);

    for (var i = 0; i < times.length && i < reminderSlots; i++) {
      final when = tz.TZDateTime.from(times[i], tz.local);
      final msg = messages[i % messages.length];
      for (final mode in [
        AndroidScheduleMode.exactAllowWhileIdle,
        AndroidScheduleMode.inexactAllowWhileIdle,
      ]) {
        try {
          await _plugin.zonedSchedule(
            _reminderBaseId + i,
            msg.$1,
            msg.$2,
            when,
            details,
            androidScheduleMode: mode,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            payload: checkInPayload,
          );
          break;
        } catch (_) {
          // ลองโหมดถัดไป (เช่น ยังไม่ได้อนุญาต exact alarm)
        }
      }
    }
  }

  Future<void> cancelCheckInReminders() async {
    for (var i = 0; i < reminderSlots; i++) {
      await _plugin.cancel(_reminderBaseId + i);
    }
  }

  Future<void> cancelAll() => _plugin.cancelAll();
}
