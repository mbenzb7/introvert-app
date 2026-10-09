import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../data/personality_quiz.dart';
import '../screens/personality_quiz_screen.dart';
import '../services/personality_quiz_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// การ์ดบุคลิกภาพบนหน้าโปรไฟล์: แสดง % Introvert จากแบบทดสอบล่าสุด หรือชวนให้ทำแบบทดสอบ
class PersonalityCard extends StatefulWidget {
  const PersonalityCard({super.key});

  @override
  State<PersonalityCard> createState() => _PersonalityCardState();
}

class _PersonalityCardState extends State<PersonalityCard> {
  PersonalityResult? _result;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await PersonalityQuizService.instance.getResult();
    if (!mounted) return;
    setState(() {
      _result = r;
      _loaded = true;
    });
  }

  Future<void> _openQuiz() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PersonalityQuizScreen()),
    );
    _load();
  }

  /// yyyy-MM-dd -> d เดือน พ.ศ.
  String _formatDate(String key) {
    const months = [
      'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
      'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
    ];
    final p = key.split('-');
    if (p.length != 3) return key;
    final y = int.tryParse(p[0]);
    final m = int.tryParse(p[1]);
    final d = int.tryParse(p[2]);
    if (y == null || m == null || d == null || m < 1 || m > 12) return key;
    return '$d ${months[m - 1]} ${y + 543}';
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const SizedBox(height: 0);
    final r = _result;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: r == null ? _empty() : _filled(r),
    );
  }

  Widget _empty() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.berrySoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.psychology_alt_rounded, color: AppColors.berry),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('บุคลิกภาพของฉัน', style: AppTextStyles.sectionHeading),
              const SizedBox(height: 2),
              Text('ลองทำแบบทดสอบ Introvert–Extrovert 12 ข้อ', style: AppTextStyles.body),
            ],
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: _openQuiz,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.berry,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('ทำเลย'),
        ),
      ],
    );
  }

  Widget _filled(PersonalityResult r) {
    final outcome = PersonalityQuiz.outcomeFor(r.percent);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('บุคลิกภาพของฉัน', style: AppTextStyles.eyebrow),
                  const SizedBox(height: 2),
                  Text(outcome.title, style: AppTextStyles.sectionHeading),
                ],
              ),
            ),
            Text(
              '${r.percent}%',
              style: AppTextStyles.greeting.copyWith(fontSize: 34, color: AppColors.berry),
            ),
          ],
        ),
        const SizedBox(height: 12),
        PersonalityBar(percent: r.percent),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text('ทำเมื่อ ${_formatDate(r.takenAt)}', style: AppTextStyles.eyebrow),
            ),
            if (r.canRetake)
              TextButton(
                onPressed: _openQuiz,
                child: Text('ทำใหม่', style: AppTextStyles.body.copyWith(color: AppColors.berry)),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text('ทำใหม่ได้อีก ${r.daysUntilRetake} วัน', style: AppTextStyles.eyebrow),
              ),
          ],
        ),
      ],
    );
  }
}
