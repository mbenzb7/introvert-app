import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../services/social_energy_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// ตั้งค่า Social Energy Tracker: % ที่ลดต่อครั้ง และเวลาพักที่แนะนำ
/// บันทึกอัตโนมัติเมื่อปล่อยสไลเดอร์ มีผลกับการบันทึกครั้งถัดไป
class EnergySettingsScreen extends StatefulWidget {
  const EnergySettingsScreen({super.key});

  @override
  State<EnergySettingsScreen> createState() => _EnergySettingsScreenState();
}

class _EnergySettingsScreenState extends State<EnergySettingsScreen> {
  SocialEnergySettings? _s;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await SocialEnergyService.instance.getSettings();
    if (!mounted) return;
    setState(() => _s = s);
  }

  void _change(SocialEnergySettings s) => setState(() => _s = s);

  Future<void> _save() async {
    final s = _s;
    if (s != null) await SocialEnergyService.instance.saveSettings(s);
  }

  Future<void> _resetDefaults() async {
    await SocialEnergyService.instance.resetSettings();
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('คืนค่าเริ่มต้นแล้ว')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.textStrong),
        title: Text('ตั้งค่าพลังงานทางสังคม', style: AppTextStyles.sectionHeading),
      ),
      body: s == null
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : ListView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
              children: [
                _sliderCard(
                  title: 'พลังงานที่ลดต่อการเข้าสังคม 1 ครั้ง',
                  valueLabel: '${(s.dropPerInteraction * 100).round()}%',
                  value: (s.dropPerInteraction * 100).roundToDouble().clamp(5.0, 30.0).toDouble(),
                  min: 5,
                  max: 30,
                  divisions: 25,
                  onChanged: (v) => _change(s.copyWith(dropPerInteraction: v.round() / 100)),
                ),
                _sliderCard(
                  title: 'เวลาพักที่แนะนำหลังเข้าสังคมครั้งแรก',
                  valueLabel: '${s.firstRestMinutes} นาที',
                  value: s.firstRestMinutes.toDouble().clamp(5.0, 60.0).toDouble(),
                  min: 5,
                  max: 60,
                  divisions: 11,
                  onChanged: (v) {
                    final first = v.round();
                    // เวลาพักสูงสุดต้องไม่น้อยกว่าเวลาพักครั้งแรก
                    final maxRest = s.maxRestMinutes < first ? first : s.maxRestMinutes;
                    _change(s.copyWith(firstRestMinutes: first, maxRestMinutes: maxRest));
                  },
                ),
                _sliderCard(
                  title: 'เวลาพักที่เพิ่มขึ้นต่อการเข้าสังคมแต่ละครั้งถัดไป',
                  valueLabel: '+${s.extraRestMinutes} นาที',
                  value: s.extraRestMinutes.toDouble().clamp(0.0, 15.0).toDouble(),
                  min: 0,
                  max: 15,
                  divisions: 15,
                  onChanged: (v) => _change(s.copyWith(extraRestMinutes: v.round())),
                ),
                _sliderCard(
                  title: 'เวลาพักที่แนะนำสูงสุด',
                  valueLabel: '${s.maxRestMinutes} นาที',
                  value: s.maxRestMinutes.toDouble().clamp(15.0, 120.0).toDouble(),
                  min: 15,
                  max: 120,
                  divisions: 21,
                  onChanged: (v) {
                    final maxRest = v.round();
                    _change(s.copyWith(
                      maxRestMinutes: maxRest < s.firstRestMinutes ? s.firstRestMinutes : maxRest,
                    ));
                  },
                ),
                const SizedBox(height: 4),
                _preview(s),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _resetDefaults,
                  icon: Icon(Icons.restart_alt_rounded, color: AppColors.berry),
                  label: Text(
                    'คืนค่าเริ่มต้น',
                    style: AppTextStyles.body.copyWith(color: AppColors.berry),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                    side: BorderSide(color: AppColors.berry),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _sliderCard({
    required String title,
    required String valueLabel,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTextStyles.body.copyWith(color: AppColors.textStrong))),
              const SizedBox(width: 12),
              Text(
                valueLabel,
                style: AppTextStyles.sectionHeading.copyWith(color: AppColors.berry),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.berry,
              inactiveTrackColor: AppColors.paperSoft,
              thumbColor: AppColors.berry,
              overlayColor: AppColors.berry.withOpacity(.12),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
              onChangeEnd: (_) => _save(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _preview(SocialEnergySettings s) {
    final dropPct = (s.dropPerInteraction * 100).round();
    final left = 100 - dropPct;
    final untilEmpty = (100 / dropPct).ceil();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.goldSoft.withOpacity(.55),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ตัวอย่างผลลัพธ์', style: AppTextStyles.sectionHeading),
          const SizedBox(height: 6),
          Text(
            'เข้าสังคม 1 ครั้ง → พลังงานเหลือ $left% พักประมาณ ${s.restMinutesFor(1)} นาที\n'
            'เข้าสังคม 3 ครั้ง → พักประมาณ ${s.restMinutesFor(3)} นาที\n'
            'พลังงานหมดเมื่อเข้าสังคมครบ $untilEmpty ครั้ง',
            style: AppTextStyles.body.copyWith(color: AppColors.textStrong, height: 1.6),
          ),
        ],
      ),
    );
  }
}
