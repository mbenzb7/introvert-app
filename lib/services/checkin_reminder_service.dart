import '../l10n/app_lang.dart' show tr;
import 'check_in_service.dart';
import 'fake_call_service.dart';

/// เตือนเช็คอินเวลา 21:00 ทุกวัน เฉพาะวันที่ยังไม่ได้เช็คอิน
///
/// แอปไม่มีเซิร์ฟเวอร์ จึงตั้งแจ้งเตือนล่วงหน้า 14 วัน แล้วตั้งใหม่ทุกครั้งที่เปิด/ปิดแอป
/// หรือเช็คอิน (ถ้าเช็คอินแล้ววันนี้ จะข้ามการเตือนของวันนี้)
class CheckInReminderService {
  CheckInReminderService._();
  static final CheckInReminderService instance = CheckInReminderService._();

  static const int hour = 21;

  static const List<(String, String)> _messages = [
    ('อย่าลืมเช็คอินนะ', 'วันนี้ยังไม่ได้เช็คอิน แวะมาเก็บคะแนนและรักษา streak ก่อนนอนนะ'),
    ('3 ทุ่มแล้ว เช็คอินหรือยัง?', 'ใช้เวลาแค่ไม่กี่วินาที แล้วค่อยพักผ่อนสบายๆ'),
    ('ก่อนจบวันนี้...', 'แตะเช็คอินสักครั้ง ให้ streak ของคุณไปต่อได้'),
    ('แวะมาทักทายหน่อยนะ', 'วันนี้ยังไม่ได้เช็คอิน ใช้เวลานิดเดียวเอง'),
  ];

  Future<void> refresh() async {
    try {
      final state = await CheckInService.instance.getState();
      final now = DateTime.now();
      final times = <DateTime>[];
      for (var i = 0; i < FakeCallService.reminderSlots; i++) {
        final at = DateTime(now.year, now.month, now.day + i, hour);
        if (!at.isAfter(now)) continue;
        if (i == 0 && state.checkedInToday) continue;
        times.add(at);
      }
      final msgs = [for (final m in _messages) (tr(m.$1), tr(m.$2))];
      await FakeCallService.instance.scheduleCheckInReminders(times, msgs);
    } catch (_) {
      // แจ้งเตือนเป็นฟีเจอร์เสริม ไม่ให้กระทบการทำงานหลัก
    }
  }
}
