import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../services/badge_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/badges_card.dart';

/// รายการ Badge ทั้งหมด แยกตามหมวด พร้อมความคืบหน้าและคะแนนโบนัส
class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  Map<String, String> _unlocked = {};
  BadgeStats? _stats;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await BadgeService.instance.evaluate();
    final u = await BadgeService.instance.getUnlocked();
    final s = await BadgeService.instance.getStats();
    if (!mounted) return;
    setState(() {
      _unlocked = u;
      _stats = s;
    });
  }

  static const _groupTitles = {
    BadgeGroup.checkIn: 'เช็คอินต่อเนื่อง',
    BadgeGroup.introvert: 'ความเป็น Introvert',
    BadgeGroup.panic: 'ปุ่มฉุกเฉิน',
    BadgeGroup.fakeCall: 'โทรปลอม',
    BadgeGroup.energy: 'วันที่พลังงานเหลือเกิน 70%',
    BadgeGroup.journal: 'บันทึกประจำวัน',
    BadgeGroup.quiz: 'แบบทดสอบ',
    BadgeGroup.article: 'อ่านบทความ',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.textStrong),
        title: Text('Badge ของฉัน', style: AppTextStyles.sectionHeading),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
        children: [
          Text(
            'ปลดล็อกแล้ว ${_unlocked.length}/${kBadges.length} • ได้ Badge แล้วรับคะแนนโบนัสทันที',
            style: AppTextStyles.body,
          ),
          for (final g in BadgeGroup.values) ...[
            Padding(
              padding: const EdgeInsets.only(top: 22, bottom: 10),
              child: Text(_groupTitles[g]!, style: AppTextStyles.sectionHeading),
            ),
            for (final b in kBadges.where((b) => b.group == g)) ...[
              _row(b),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }

  Widget _row(BadgeDef b) {
    final date = _unlocked[b.id];
    final done = date != null;
    final cur = _stats?.valueFor(b.group) ?? 0;
    final progress = (cur / b.threshold).clamp(0.0, 1.0).toDouble();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          BadgeMedal(icon: b.icon, unlocked: done),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.title, style: AppTextStyles.sectionHeading),
                const SizedBox(height: 2),
                Text(b.description, style: AppTextStyles.body),
                const SizedBox(height: 8),
                if (done)
                  Text('ได้เมื่อ $date',
                      style: AppTextStyles.eyebrow
                          .copyWith(color: AppColors.gold))
                else
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: AppColors.paperSoft,
                            color: AppColors.berry,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        b.group == BadgeGroup.introvert
                            ? '$cur/${b.threshold}%'
                            : '$cur/${b.threshold}',
                        style: AppTextStyles.eyebrow,
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: done ? AppColors.paperSoft : AppColors.goldSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text('+${b.bonus}',
                style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textStrong)),
          ),
        ],
      ),
    );
  }
}
