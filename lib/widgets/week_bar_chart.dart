import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../theme/app_colors.dart';

class WeekBarChart extends StatelessWidget {
  final List<(String label, int count)> data;

  const WeekBarChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final maxCount = data.map((e) => e.$2).fold<int>(1, (a, b) => a > b ? a : b);
    final safeMax = maxCount == 0 ? 1 : maxCount;

    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((entry) {
          final isToday = entry == data.last;
          final barHeight = entry.$2 == 0 ? 4.0 : (entry.$2 / safeMax) * 96 + 8;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${entry.$2}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isToday ? AppColors.inkDeep : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: isToday ? AppColors.gold : AppColors.slateSoft,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.$1,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                      color: isToday ? AppColors.textStrong : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
