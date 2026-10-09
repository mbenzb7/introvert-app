import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../services/check_in_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_palette.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_themes.dart';
import '../theme/theme_controller.dart';

/// เลือกโหมดสว่าง/มืด และชุดสีของแอป — บางธีมต้องแลกด้วยคะแนนเช็คอิน
class ThemeScreen extends StatefulWidget {
  const ThemeScreen({super.key});

  @override
  State<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends State<ThemeScreen> {
  final _ctrl = ThemeController.instance;
  int _points = 0;

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    final st = await CheckInService.instance.getState();
    if (!mounted) return;
    setState(() => _points = st.points);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _tap(AppThemeDef t) async {
    if (_ctrl.isUnlocked(t.id)) {
      await _ctrl.select(t.id);
      return;
    }
    if (_points < t.cost) {
      _snack('ต้องใช้ ${t.cost} คะแนน (ตอนนี้มี $_points) เช็คอินทุกวันเพื่อสะสมเพิ่มนะ');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('แลกธีม "${t.name}"'),
        content: Text('ใช้ ${t.cost} คะแนน จากที่มีอยู่ $_points คะแนน'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ยกเลิก')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('แลกเลย')),
        ],
      ),
    );
    if (ok != true) return;
    final spent = await CheckInService.instance.spendPoints(t.cost);
    if (!mounted) return;
    if (!spent) {
      _snack('คะแนนไม่พอ');
      await _loadPoints();
      return;
    }
    await _ctrl.markUnlocked(t.id);
    await _ctrl.select(t.id);
    await _loadPoints();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.paper,
          appBar: AppBar(
            backgroundColor: AppColors.paper,
            elevation: 0,
            scrolledUnderElevation: 0,
            iconTheme: IconThemeData(color: AppColors.textStrong),
            title: Text('ธีมและโหมดมืด', style: AppTextStyles.sectionHeading),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
            children: [
              Text('โหมดแสง', style: AppTextStyles.sectionHeading),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('ตามเครื่อง'),
                        icon: Icon(Icons.brightness_auto_rounded)),
                    ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('สว่าง'),
                        icon: Icon(Icons.light_mode_rounded)),
                    ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('มืด'),
                        icon: Icon(Icons.dark_mode_rounded)),
                  ],
                  selected: {_ctrl.mode},
                  onSelectionChanged: (s) => _ctrl.setMode(s.first),
                ),
              ),
              const SizedBox(height: 26),
              Row(
                children: [
                  Expanded(
                      child: Text('ชุดสี', style: AppTextStyles.sectionHeading)),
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
                        Icon(Icons.stars_rounded,
                            size: 16, color: AppColors.gold),
                        const SizedBox(width: 6),
                        Text('$_points คะแนน',
                            style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textStrong)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final t in AppThemes.all) ...[
                _themeCard(t),
                const SizedBox(height: 10),
              ],
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'สะสมคะแนนด้วยการเช็คอินรายวันที่หน้าแรก',
                  style: AppTextStyles.body,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _themeCard(AppThemeDef t) {
    final selected = _ctrl.themeId == t.id;
    final unlocked = _ctrl.isUnlocked(t.id);
    final pal = t.paletteFor(_ctrl.brightness);
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _tap(t),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.berry : Colors.transparent,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              _swatch(pal),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.name, style: AppTextStyles.sectionHeading),
                    const SizedBox(height: 2),
                    Text(t.description, style: AppTextStyles.body),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (selected)
                Icon(Icons.check_circle_rounded, color: AppColors.berry)
              else if (unlocked)
                Text('ใช้ธีมนี้', style: AppTextStyles.body)
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_rounded,
                        size: 16, color: AppColors.slate),
                    const SizedBox(width: 4),
                    Text('${t.cost}',
                        style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textStrong)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _swatch(AppPalette p) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: p.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.paperSoft),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 8,
            top: 8,
            right: 8,
            height: 22,
            child: Container(
              decoration: BoxDecoration(
                color: p.inkDeep,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          Positioned(
            left: 8,
            bottom: 8,
            width: 20,
            height: 14,
            child: Container(
              decoration: BoxDecoration(
                color: p.berry,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            width: 14,
            height: 14,
            child: Container(
              decoration: BoxDecoration(
                color: p.gold,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
