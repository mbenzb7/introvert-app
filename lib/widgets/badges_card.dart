import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../screens/badges_screen.dart';
import '../services/badge_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// การ์ดสรุป Badge บนหน้าโปรไฟล์: จำนวนที่ได้ + แถวไอคอน แตะเพื่อดูทั้งหมด
class BadgesCard extends StatefulWidget {
  const BadgesCard({super.key});

  @override
  State<BadgesCard> createState() => _BadgesCardState();
}

class _BadgesCardState extends State<BadgesCard> {
  Map<String, String>? _unlocked;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await BadgeService.instance.evaluate();
    final u = await BadgeService.instance.getUnlocked();
    if (!mounted) return;
    setState(() => _unlocked = u);
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = _unlocked ?? const <String, String>{};
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const BadgesScreen()),
          );
          _load();
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Badge ของฉัน',
                        style: AppTextStyles.sectionHeading),
                  ),
                  Text('${unlocked.length}/${kBadges.length}',
                      style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textStrong)),
                  Icon(Icons.chevron_right_rounded,
                      color: AppColors.slateSoft),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(builder: (context, c) {
                // 6 คอลัมน์เสมอ: ขนาดเหรียญปรับตามความกว้างการ์ด ชิดซ้าย-ขวาเท่ากัน
                const perRow = 6, gap = 8.0, maxRows = 3;
                final size = (c.maxWidth - gap * (perRow - 1)) / perRow;
                final slots = perRow * maxRows;
                // ที่ได้แล้ว (ใหม่สุดก่อน) แล้วตามด้วยที่ยังไม่ได้ตามลำดับ
                final got = kBadges
                    .where((b) => unlocked.containsKey(b.id))
                    .toList()
                  ..sort((x, y) => unlocked[y.id]!.compareTo(unlocked[x.id]!));
                final rest =
                    kBadges.where((b) => !unlocked.containsKey(b.id)).toList();
                final ordered = [...got, ...rest];
                final overflow = ordered.length > slots;
                final shown =
                    overflow ? ordered.take(slots - 1).toList() : ordered;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final b in shown)
                      BadgeMedal(
                          icon: b.icon,
                          unlocked: unlocked.containsKey(b.id),
                          size: size),
                    if (overflow)
                      Container(
                        width: size,
                        height: size,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.paperSoft,
                        ),
                        child: Text(
                          '+${ordered.length - shown.length}',
                          style: AppTextStyles.eyebrow.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textStrong),
                        ),
                      ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

/// เหรียญ Badge วงกลม (ปลดล็อกแล้วเป็นสีทอง ยังไม่ได้เป็นสีเทา)
class BadgeMedal extends StatelessWidget {
  const BadgeMedal({
    super.key,
    required this.icon,
    required this.unlocked,
    this.size = 48,
  });

  final IconData icon;
  final bool unlocked;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: unlocked ? AppColors.goldSoft : AppColors.paperSoft,
        border: unlocked ? Border.all(color: AppColors.gold, width: 1.5) : null,
      ),
      child: Icon(
        unlocked ? icon : Icons.lock_rounded,
        size: size * 0.5,
        color: unlocked ? AppColors.gold : AppColors.slateSoft,
      ),
    );
  }
}
