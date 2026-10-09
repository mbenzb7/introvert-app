import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../data/personality_quiz.dart';
import '../services/badge_service.dart';
import '../services/personality_quiz_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// แบบทดสอบ Introvert–Extrovert: ตอบทีละข้อ ย้อนกลับได้ แล้วแสดงผลพร้อมบันทึกอัตโนมัติ
class PersonalityQuizScreen extends StatefulWidget {
  const PersonalityQuizScreen({super.key});

  @override
  State<PersonalityQuizScreen> createState() => _PersonalityQuizScreenState();
}

class _PersonalityQuizScreenState extends State<PersonalityQuizScreen> {
  final List<int?> _answers =
      List<int?>.filled(PersonalityQuiz.questions.length, null);
  int _index = 0;
  QuizOutcome? _outcome;

  /// ผลที่บันทึกไว้ (ล่าสุด) — ใช้แสดงวันที่ทำใหม่ได้
  PersonalityResult? _saved;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  /// ถ้าเพิ่งทำไปไม่ถึง 30 วัน ให้แสดงผลเดิมแทนการเริ่มทำใหม่
  Future<void> _init() async {
    final r = await PersonalityQuizService.instance.getResult();
    if (!mounted) return;
    setState(() {
      _saved = r;
      if (r != null && !r.canRetake) {
        _outcome = PersonalityQuiz.outcomeFor(r.percent);
      }
      _loading = false;
    });
  }

  void _answer(int value) {
    setState(() => _answers[_index] = value);
    final isLast = _index == PersonalityQuiz.questions.length - 1;
    if (!isLast) {
      // หน่วงนิดเดียวให้เห็นว่าเลือกแล้ว ก่อนไปข้อถัดไป
      Future.delayed(const Duration(milliseconds: 180), () {
        if (!mounted) return;
        setState(() => _index++);
      });
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final answers = _answers.map((a) => a ?? 3).toList();
    final percent = PersonalityQuiz.percentFor(answers);
    final saved = await PersonalityQuizService.instance.saveResult(percent);
    BadgeService.instance.evaluate();
    if (!mounted) return;
    setState(() {
      _saved = saved;
      _outcome = PersonalityQuiz.outcomeFor(percent);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.textStrong),
        title: Text('แบบทดสอบ Introvert–Extrovert', style: AppTextStyles.sectionHeading),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : (_outcome == null ? _questionView() : _resultView(_outcome!)),
    );
  }

  Widget _questionView() {
    final total = PersonalityQuiz.questions.length;
    final q = PersonalityQuiz.questions[_index];
    final selected = _answers[_index];

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
      children: [
        Row(
          children: [
            Text('ข้อ ${_index + 1} / $total', style: AppTextStyles.eyebrow),
            const Spacer(),
            if (_index > 0)
              TextButton.icon(
                onPressed: () => setState(() => _index--),
                icon: Icon(Icons.arrow_back_rounded, size: 16, color: AppColors.slate),
                label: Text('ย้อนกลับ', style: AppTextStyles.body),
              ),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (_index + 1) / total,
            minHeight: 6,
            backgroundColor: AppColors.paperSoft,
            valueColor: AlwaysStoppedAnimation(AppColors.berry),
          ),
        ),
        const SizedBox(height: 28),
        Text(q.text, style: AppTextStyles.journalQuestion.copyWith(fontSize: 18)),
        const SizedBox(height: 24),
        for (var v = 5; v >= 1; v--) ...[
          _option(v, PersonalityQuiz.answerLabels[v - 1], selected == v),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _option(int value, String label, bool isSelected) {
    return Material(
      color: isSelected ? AppColors.berry : AppColors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _answer(value),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isSelected ? AppColors.berry : AppColors.paperSoft),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textStrong,
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultView(QuizOutcome o) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.inkDeep, AppColors.inkDeep2],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ระดับความเป็น Introvert', style: AppTextStyles.energyStatus),
              const SizedBox(height: 6),
              Text(
                '${o.percent}%',
                style: AppTextStyles.greeting.copyWith(
                  fontSize: 56,
                  color: AppColors.textOnDark,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 16),
              PersonalityBar(percent: o.percent, onDark: true),
              const SizedBox(height: 16),
              Text(
                o.message,
                style: AppTextStyles.greeting.copyWith(
                  fontSize: 19,
                  color: AppColors.textOnDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(o.title, style: AppTextStyles.sectionHeading),
        const SizedBox(height: 6),
        Text(o.detail, style: AppTextStyles.body.copyWith(height: 1.6)),
        const SizedBox(height: 14),
        Text(PersonalityQuiz.disclaimer, style: AppTextStyles.eyebrow),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            backgroundColor: AppColors.berry,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('เสร็จสิ้น'),
        ),
        const SizedBox(height: 10),
        if (_saved != null) ...[
          Center(
            child: Text(
              'ทำแบบทดสอบใหม่ได้อีกครั้งในอีก ${_saved!.daysUntilRetake} วัน '
              '(วันที่ ${_saved!.nextAvailableLabel})',
              style: AppTextStyles.eyebrow,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }
}

/// แถบสเกล Extrovert (0%) ← → Introvert (100%) แสดงตำแหน่งของผล
class PersonalityBar extends StatelessWidget {
  final int percent;
  final bool onDark;

  const PersonalityBar({super.key, required this.percent, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final track = onDark ? Colors.white.withOpacity(.18) : AppColors.paperSoft;
    final fill = onDark ? AppColors.goldSoft : AppColors.berry;
    final labelColor = onDark ? AppColors.textOnDarkMuted : AppColors.textMuted;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 10,
            child: Stack(
              children: [
                Container(color: track),
                FractionallySizedBox(
                  widthFactor: (percent.clamp(0, 100)) / 100,
                  child: Container(color: fill),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Extrovert', style: TextStyle(fontSize: 11, color: labelColor)),
            Text('Introvert', style: TextStyle(fontSize: 11, color: labelColor)),
          ],
        ),
      ],
    );
  }
}
