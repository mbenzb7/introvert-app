import 'package:flutter/material.dart';
import '../data/room_items.dart';
import '../services/check_in_service.dart';
import '../services/room_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/room_scene.dart';

/// ห้องของฉัน: แต่งห้องและตัวละครด้วยคะแนนเช็คอิน
class RoomScreen extends StatefulWidget {
  const RoomScreen({super.key});

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  RoomState? _state;
  int _points = 0;
  RoomSlot _slot = RoomSlot.body;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await RoomService.instance.getState();
    final c = await CheckInService.instance.getState();
    if (!mounted) return;
    setState(() {
      _state = s;
      _points = c.points;
    });
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _tapItem(RoomItem item) async {
    final st = _state;
    if (st == null) return;
    if (st.isOwned(item)) {
      await RoomService.instance.equip(item);
      await _load();
      return;
    }
    if (_points < item.cost) {
      _snack('ต้องใช้ ${item.cost} คะแนน (ตอนนี้มี $_points) เช็คอินเพิ่มเพื่อสะสมนะ');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('แลก "${item.name}"'),
        content: Text('ใช้ ${item.cost} คะแนน จากที่มีอยู่ $_points คะแนน'),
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
    final r = await RoomService.instance.buy(item);
    if (!mounted) return;
    if (r == RoomBuyResult.notEnoughPoints) {
      _snack('คะแนนไม่พอ');
    } else {
      await RoomService.instance.equip(item);
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final st = _state;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.textStrong),
        title: Text('ห้องของฉัน', style: AppTextStyles.sectionHeading),
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.goldSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, size: 16, color: AppColors.gold),
                  const SizedBox(width: 4),
                  Text('$_points',
                      style: AppTextStyles.sectionHeading
                          .copyWith(color: AppColors.textStrong)),
                ],
              ),
            ),
          ),
        ],
      ),
      body: st == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
              children: [
                RoomScene(state: st),
                const SizedBox(height: 16),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: RoomSlot.values.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final s = RoomSlot.values[i];
                      final selected = s == _slot;
                      return ChoiceChip(
                        label: Text(s.label),
                        selected: selected,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _slot = s),
                        selectedColor: AppColors.berry,
                        backgroundColor: AppColors.card,
                        side: BorderSide(
                            color: selected
                                ? AppColors.berry
                                : AppColors.paperSoft),
                        labelStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : AppColors.textStrong,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(builder: (context, c) {
                  const gap = 10.0;
                  final tileW = (c.maxWidth - gap * 2) / 3;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final item in RoomItems.forSlot(_slot))
                        SizedBox(width: tileW, child: _tile(item, st)),
                    ],
                  );
                }),
                const SizedBox(height: 14),
                Text('สะสมคะแนนจากเช็คอินรายวันและ Badge แล้วมาแต่งห้องได้เรื่อยๆ',
                    style: AppTextStyles.body),
              ],
            ),
    );
  }

  Widget _preview(RoomItem item) {
    const size = 44.0;
    if (item.isNone) {
      return Icon(Icons.block_rounded, size: 26, color: AppColors.slateSoft);
    }
    if (item.icon != null) {
      return Icon(item.icon, size: 30, color: item.color);
    }
    return Container(
      width: size * 0.7,
      height: size * 0.7,
      decoration: BoxDecoration(
        color: item.color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black.withOpacity(.15)),
      ),
    );
  }

  Widget _tile(RoomItem item, RoomState st) {
    final owned = st.isOwned(item);
    final equipped = st.isEquipped(item);
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _tapItem(item),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: equipped ? AppColors.berry : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              SizedBox(height: 44, child: Center(child: _preview(item))),
              const SizedBox(height: 6),
              Text(item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textStrong)),
              const SizedBox(height: 4),
              if (equipped)
                Text('ใส่อยู่',
                    style: AppTextStyles.eyebrow
                        .copyWith(color: AppColors.berry))
              else if (owned)
                Text('ใช้', style: AppTextStyles.eyebrow)
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded, size: 13, color: AppColors.gold),
                    const SizedBox(width: 2),
                    Text('${item.cost}',
                        style: AppTextStyles.eyebrow.copyWith(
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
}
