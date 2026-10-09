import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../services/social_energy_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'energy_bar_chart.dart';

enum _Range { week, month, year }

const _weekdayShort = ['จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส', 'อา'];
const _weekdayFull = [
  'จันทร์', 'อังคาร', 'พุธ', 'พฤหัสบดี', 'ศุกร์', 'เสาร์', 'อาทิตย์',
];
const _monthShort = [
  'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
  'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
];

/// สรุปการเข้าสังคมย้อนหลัง: 7 วัน / 30 วัน / 12 เดือน พร้อมกราฟและ pattern
class EnergySummaryCard extends StatefulWidget {
  const EnergySummaryCard({super.key});

  @override
  State<EnergySummaryCard> createState() => _EnergySummaryCardState();
}

class _EnergySummaryCardState extends State<EnergySummaryCard> {
  Map<String, int>? _history;
  _Range _range = _Range.week;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final h = await SocialEnergyService.instance.getHistory();
    if (!mounted) return;
    setState(() => _history = h);
  }

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  /// สร้างข้อมูลแท่งตามช่วงที่เลือก (เก่า -> ใหม่)
  List<BarDatum> _buildBars() {
    final h = _history ?? {};
    final today = _today;

    switch (_range) {
      case _Range.week:
        return List.generate(7, (i) {
          final d = today.subtract(Duration(days: 6 - i));
          return BarDatum(
            label: _weekdayShort[d.weekday - 1],
            description: '${_weekdayFull[d.weekday - 1]} ${d.day} ${_monthShort[d.month - 1]}',
            value: h[SocialEnergyService.keyFor(d)] ?? 0,
          );
        });
      case _Range.month:
        return List.generate(30, (i) {
          final d = today.subtract(Duration(days: 29 - i));
          return BarDatum(
            label: (d.day % 5 == 0 || i == 29) ? '${d.day}' : '',
            description: '${_weekdayFull[d.weekday - 1]} ${d.day} ${_monthShort[d.month - 1]}',
            value: h[SocialEnergyService.keyFor(d)] ?? 0,
          );
        });
      case _Range.year:
        return List.generate(12, (i) {
          final m = DateTime(today.year, today.month - (11 - i), 1);
          final prefix = '${m.year}-${m.month.toString().padLeft(2, '0')}-';
          var sum = 0;
          h.forEach((k, v) {
            if (k.startsWith(prefix)) sum += v;
          });
          return BarDatum(
            label: _monthShort[m.month - 1],
            description: '${_monthShort[m.month - 1]} ${m.year + 543}',
            value: sum,
          );
        });
    }
  }

  /// จำนวนวันที่ใช้หารค่าเฉลี่ย: นับจากวันแรกที่มีข้อมูล (หรือต้นช่วง ถ้าใหม่กว่า) ถึงวันนี้
  int _averageDays(int rangeDays) {
    final h = _history ?? {};
    if (h.isEmpty) return rangeDays;
    final first = h.keys.reduce((a, b) => a.compareTo(b) < 0 ? a : b);
    final p = first.split('-');
    final firstDate = DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
    final sinceFirst = _today.difference(firstDate).inDays + 1;
    return sinceFirst < rangeDays ? (sinceFirst < 1 ? 1 : sinceFirst) : rangeDays;
  }

  String _rangeCaption() {
    switch (_range) {
      case _Range.week:
        return '7 วันล่าสุด';
      case _Range.month:
        return '30 วันล่าสุด';
      case _Range.year:
        return '12 เดือนล่าสุด';
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = _history;
    return Container(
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
                child: Text('การเข้าสังคมของฉัน', style: AppTextStyles.sectionHeading),
              ),
              Text(_rangeCaption(), style: AppTextStyles.eyebrow),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _chip('สัปดาห์', _Range.week),
              const SizedBox(width: 8),
              _chip('เดือน', _Range.month),
              const SizedBox(width: 8),
              _chip('ปี', _Range.year),
            ],
          ),
          const SizedBox(height: 16),
          if (history == null)
            const SizedBox(
              height: 160,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (history.isEmpty)
            _empty()
          else
            _content(),
        ],
      ),
    );
  }

  Widget _chip(String label, _Range r) {
    final selected = _range == r;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(() => _range = r),
      selectedColor: AppColors.berry,
      backgroundColor: AppColors.paper,
      side: BorderSide(color: selected ? AppColors.berry : AppColors.paperSoft),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : AppColors.textStrong,
      ),
    );
  }

  Widget _empty() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Icon(Icons.bar_chart_rounded, size: 40, color: AppColors.slateSoft),
          const SizedBox(height: 10),
          Text(
            'ยังไม่มีข้อมูล เริ่มเก็บตั้งแต่ตอนนี้แล้ว\nกด "บันทึกการเข้าสังคม" ที่หน้าแรก กราฟจะค่อยๆ เติมให้',
            style: AppTextStyles.body,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _content() {
    final bars = _buildBars();
    final total = bars.fold<int>(0, (a, b) => a + b.value);

    // ค่าเฉลี่ยต่อวัน (สำหรับสัปดาห์/เดือน) หรือต่อเดือน (สำหรับปี)
    late final String avgText;
    late final String peakTitle;
    late final String peakText;

    if (_range == _Range.year) {
      avgText = 'ต่อเดือน ${(total / 12).toStringAsFixed(1)}';
      peakTitle = 'เดือนที่เยอะสุด';
      final maxBar = bars.reduce((a, b) => b.value > a.value ? b : a);
      peakText = maxBar.value == 0 ? '-' : '${maxBar.label} (${maxBar.value})';
    } else {
      final days = _range == _Range.week ? 7 : 30;
      avgText = 'ต่อวัน ${(total / _averageDays(days)).toStringAsFixed(1)}';
      peakTitle = 'วันที่เยอะสุด';
      peakText = _busiestWeekday(bars);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EnergyBarChart(key: ValueKey(_range), data: bars),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _miniStat('รวม', '$total ครั้ง')),
            Expanded(child: _miniStat('เฉลี่ย', avgText)),
            Expanded(child: _miniStat(peakTitle, peakText)),
          ],
        ),
      ],
    );
  }

  /// หาวันในสัปดาห์ที่มียอดรวมสูงสุดในช่วงที่แสดง (pattern ว่าวันไหนเข้าสังคมเยอะ)
  String _busiestWeekday(List<BarDatum> bars) {
    final today = _today;
    final sums = List<int>.filled(7, 0);
    for (var i = 0; i < bars.length; i++) {
      final d = today.subtract(Duration(days: bars.length - 1 - i));
      sums[d.weekday - 1] += bars[i].value;
    }
    var best = 0;
    for (var i = 1; i < 7; i++) {
      if (sums[i] > sums[best]) best = i;
    }
    return sums[best] == 0 ? '-' : '${_weekdayFull[best]} (${sums[best]})';
  }

  Widget _miniStat(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.eyebrow),
        const SizedBox(height: 2),
        Text(value, style: AppTextStyles.sectionHeading.copyWith(fontSize: 14)),
      ],
    );
  }
}
