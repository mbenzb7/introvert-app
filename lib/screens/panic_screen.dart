import '../services/badge_service.dart';
import '../services/panic_stats_service.dart';
import 'dart:math';
import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../data/panic_excuses.dart';

/// หน้าจอ "ปุ่มฉุกเฉิน" — ช่วยลดความวิตกกังวลเฉียบพลันด้วยการฝึกหายใจแบบ
/// box breathing (4-4-4-4) พร้อมข้อความขอตัวออกจากสถานการณ์แบบสุภาพ
/// ที่คัดลอกไปใช้ได้ทันที
class PanicScreen extends StatefulWidget {
  const PanicScreen({super.key});

  @override
  State<PanicScreen> createState() => _PanicScreenState();
}

enum _BreathPhase { inhale, exhale }

class _PanicScreenState extends State<PanicScreen>
    with SingleTickerProviderStateMixin {
  static const _phaseSeconds = 4;
  late final AnimationController _controller;
  final Random _random = Random();
  late String _excuse;

  @override
  void initState() {
    super.initState();
    PanicStatsService.instance
        .record()
        .then((_) => BadgeService.instance.evaluate());
    _excuse = PanicExcuses.messages[_random.nextInt(PanicExcuses.messages.length)];
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _phaseSeconds * 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  _BreathPhase _phaseAt(double t) {
    // t = 0..1 across the full 8s cycle, split into 2 equal halves
    if (t < 0.5) return _BreathPhase.inhale;
    return _BreathPhase.exhale;
  }

  String _labelFor(_BreathPhase phase) {
    switch (phase) {
      case _BreathPhase.inhale:
        return 'หายใจเข้า';
      case _BreathPhase.exhale:
        return 'หายใจออก';
    }
  }

  double _scaleFor(_BreathPhase phase, double tWithinPhase) {
    // tWithinPhase = 0..1 within the current half
    const minScale = 0.62;
    const maxScale = 1.0;
    switch (phase) {
      case _BreathPhase.inhale:
        return minScale + (maxScale - minScale) * tWithinPhase;
      case _BreathPhase.exhale:
        return maxScale - (maxScale - minScale) * tWithinPhase;
    }
  }

  void _pickNewExcuse() {
    setState(() {
      _excuse = PanicExcuses.messages[_random.nextInt(PanicExcuses.messages.length)];
    });
  }

  void _copyExcuse() {
    Clipboard.setData(ClipboardData(text: tr(_excuse)));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('คัดลอกข้อความแล้ว')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.close_rounded, color: AppColors.textOnDark),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'ใจเย็นๆ ไว้นะ',
                style: AppTextStyles.greeting.copyWith(color: AppColors.textOnDark),
              ),
              const SizedBox(height: 4),
              Text(
                'ลองหายใจตามจังหวะนี้สัก 2-3 รอบ',
                style: TextStyle(color: AppColors.textOnDarkMuted, fontSize: 13),
              ),
              const Spacer(),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = _controller.value;
                  final phase = _phaseAt(t);
                  final phaseIndex = (t * 2).floor().clamp(0, 1);
                  final tWithinPhase = (t * 2) - phaseIndex;
                  final scale = _scaleFor(phase, tWithinPhase);

                  return Column(
                    children: [
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: Center(
                          child: Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 180,
                              height: 180,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.gold.withOpacity(.85),
                                    AppColors.berry.withOpacity(.55),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        _labelFor(phase),
                        style: TextStyle(
                          color: AppColors.textOnDark,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.inkDeep2,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ข้อความขอตัวออกจากสถานการณ์',
                      style: TextStyle(color: AppColors.textOnDarkMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _excuse,
                      style: TextStyle(
                        color: AppColors.textOnDark,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickNewExcuse,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('ข้อความอื่น'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textOnDark,
                              side: BorderSide(color: Colors.white.withOpacity(.3)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _copyExcuse,
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: const Text('คัดลอก'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: AppColors.inkDeep,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
