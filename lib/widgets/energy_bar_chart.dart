import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class BarDatum {
  /// ป้ายใต้แท่ง (ว่างได้ ถ้าไม่ต้องการแสดงป้ายของแท่งนี้)
  final String label;

  /// ข้อความอธิบายแท่งนี้ตอนแตะ เช่น "พุธ 8 ต.ค."
  final String description;

  final int value;

  const BarDatum({
    required this.label,
    required this.description,
    required this.value,
  });
}

/// กราฟแท่งเดียวสี (จำนวนครั้งที่เข้าสังคม) แท่งสุดท้าย (ปัจจุบัน) ถูกเลือกไว้เป็นค่าเริ่มต้น
/// แตะที่แท่งเพื่อดูค่าของแท่งนั้น
class EnergyBarChart extends StatefulWidget {
  final List<BarDatum> data;
  const EnergyBarChart({super.key, required this.data});

  @override
  State<EnergyBarChart> createState() => _EnergyBarChartState();
}

class _EnergyBarChartState extends State<EnergyBarChart> {
  static const double _plotHeight = 110;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    if (data.isEmpty) return const SizedBox.shrink();

    final selected = (_selected ?? data.length - 1).clamp(0, data.length - 1).toInt();
    final maxValue = data.map((d) => d.value).fold<int>(0, (a, b) => a > b ? a : b);
    final safeMax = maxValue == 0 ? 1 : maxValue;
    final dense = data.length > 14;
    final gap = dense ? 2.0 : 6.0;

    final chosen = data[selected];

    return Semantics(
      label: tr('กราฟจำนวนครั้งที่เข้าสังคม ${chosen.description} ${chosen.value} ครั้ง'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ค่าของแท่งที่เลือก
          Row(
            children: [
              Text(chosen.description, style: AppTextStyles.body),
              const Spacer(),
              Text(
                '${chosen.value} ครั้ง',
                style: AppTextStyles.sectionHeading.copyWith(color: AppColors.berry),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: _plotHeight + 22,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < data.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _selected = i),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: gap / 2),
                        child: _bar(data[i], i == selected, safeMax, dense),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(BarDatum d, bool isSelected, int safeMax, bool dense) {
    final height = d.value == 0 ? 3.0 : (d.value / safeMax) * (_plotHeight - 8) + 6;
    final color = d.value == 0
        ? AppColors.paperSoft
        : (isSelected ? AppColors.berry : AppColors.berry.withOpacity(.55));

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          height: height,
          decoration: BoxDecoration(
            color: color,
            // มุมมนเฉพาะปลายแท่ง ฐานตรงติดเส้นแกน
            borderRadius: BorderRadius.vertical(top: Radius.circular(dense ? 3 : 5)),
          ),
        ),
        Container(height: 1.5, color: AppColors.paperSoft),
        const SizedBox(height: 4),
        SizedBox(
          height: 16,
          child: OverflowBox(
            maxWidth: 40,
            child: Text(
              d.label,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected ? AppColors.textStrong : AppColors.textMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
