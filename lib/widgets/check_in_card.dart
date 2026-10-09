import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../services/badge_service.dart';
import '../services/check_in_service.dart';
import '../services/checkin_reminder_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// การ์ดเช็คอินรายวันบนหน้าแรก: แสดง streak, คะแนนสะสม, 7 วันล่าสุด และปุ่มเช็คอิน
class CheckInCard extends StatefulWidget {
  const CheckInCard({super.key});

  @override
  State<CheckInCard> createState() => _CheckInCardState();
}

class _CheckInCardState extends State<CheckInCard> {
  CheckInState? _state;
  bool _busy = false;

  static const _dayLabels = ['จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส', 'อา'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await CheckInService.instance.getState();
    if (!mounted) return;
    setState(() => _state = s);
  }

  Future<void> _checkIn() async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await CheckInService.instance.checkIn();
    if (!mounted) return;
    setState(() {
      _state = result.state;
      _busy = false;
    });
    // เช็คอินแล้ว: ยกเลิกเตือน 3 ทุ่มของวันนี้
    CheckInReminderService.instance.refresh();
    if (!result.alreadyCheckedIn) {
      final fresh = await BadgeService.instance.evaluate(notify: false);
      var msg = 'เช็คอินแล้ว ได้ +${result.earned} คะแนน';
      if (fresh.isNotEmpty) {
        final names = fresh.map((b) => '"${b.title}"').join(', ');
        final bonus = fresh.fold<int>(0, (a, b) => a + b.bonus);
        msg += '\nได้ Badge ใหม่: $names +$bonus คะแนน';
        await _load();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    }
  }

  /// รีเซ็ตข้อมูลเช็คอิน (ใช้ได้เฉพาะตอนรันแบบ debug เท่านั้น: กดค้างที่หัวข้อการ์ด)
  Future<void> _debugReset() async {
    if (!kDebugMode) return;
    await CheckInService.instance.resetAll();
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('รีเซ็ตข้อมูลเช็คอินแล้ว (โหมดทดสอบ)')),
    );
  }

  /// 7 วันล่าสุดที่จบที่วันนี้ (เก่า -> ใหม่)
  List<DateTime> _lastSevenDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
  }

  @override
  Widget build(BuildContext context) {
    final s = _state;
    final days = _lastSevenDays();

    return Container(
      margin: const EdgeInsets.only(top: 14, bottom: 22),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onLongPress: _debugReset,
                      child: Text('เช็คอินรายวัน',
                          style: AppTextStyles.sectionHeading),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s == null
                          ? ' '
                          : s.streak > 0
                              ? 'ต่อเนื่อง ${s.streak} วัน'
                              : 'เริ่มสะสม streak วันนี้เลย',
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded,
                        size: 18, color: AppColors.gold),
                    const SizedBox(width: 4),
                    Text(
                      '${s?.points ?? 0}',
                      style: AppTextStyles.sectionHeading
                          .copyWith(color: AppColors.textStrong),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: days.map((d) {
              final done = s?.checkedInOn(d) ?? false;
              final isToday = d == days.last;
              return Column(
                children: [
                  Text(_dayLabels[d.weekday - 1], style: AppTextStyles.eyebrow),
                  const SizedBox(height: 6),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? AppColors.berry : AppColors.paperSoft,
                      border: isToday && !done
                          ? Border.all(color: AppColors.berry, width: 1.5)
                          : null,
                    ),
                    child: done
                        ? const Icon(Icons.check_rounded,
                            size: 18, color: Colors.white)
                        : null,
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: (s == null || s.checkedInToday || _busy)
                  ? null
                  : _checkIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.berry,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.paperSoft,
                disabledForegroundColor: AppColors.textMuted,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                s?.checkedInToday == true
                    ? 'เช็คอินวันนี้แล้ว ✓'
                    : 'เช็คอินวันนี้',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
