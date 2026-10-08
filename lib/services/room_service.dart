import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/room_items.dart';
import 'check_in_service.dart';

/// สถานะห้อง: ของที่ซื้อแล้ว และของที่ใส่อยู่ในแต่ละช่อง
class RoomState {
  const RoomState({required this.owned, required this.equipped});

  final Set<String> owned;
  final Map<RoomSlot, String> equipped;

  /// ช่วงทดลอง: true = ทุกอย่างใส่ได้ฟรี (ราคายังอยู่ครบ ตั้งเป็น false เพื่อเปิดระบบแลกคะแนน)
  static const bool unlockAllForTesting = true;

  bool isOwned(RoomItem item) =>
      unlockAllForTesting || item.cost == 0 || owned.contains(item.id);

  /// เพศของตัวละครที่เลือกอยู่ (male / female / neutral)
  String get gender {
    final id = equipped[RoomSlot.body] ?? RoomItems.defaults[RoomSlot.body];
    return RoomItems.byId(id ?? '')?.style ?? 'neutral';
  }

  String? _defaultId(RoomSlot slot) {
    if (slot == RoomSlot.hairStyle) {
      // ยังไม่เลือกทรงผม: ใช้ทรงตั้งต้นตามเพศ
      return gender == 'female' ? 'hs_long' : 'hs_short';
    }
    return RoomItems.defaults[slot];
  }

  /// ไอเทมที่ใส่อยู่ในช่อง (null = ไม่ใส่/ไม่ใช้)
  RoomItem? equippedItem(RoomSlot slot) {
    final id = equipped[slot] ?? _defaultId(slot);
    if (id == null) return null;
    final item = RoomItems.byId(id);
    if (item == null || item.isNone) return null;
    return item;
  }

  bool isEquipped(RoomItem item) {
    final id = equipped[item.slot] ?? _defaultId(item.slot);
    return (id ?? item.slot.noneId) == item.id;
  }
}

enum RoomBuyResult { ok, notEnoughPoints, alreadyOwned }

class RoomService {
  RoomService._();
  static final RoomService instance = RoomService._();

  static const _kOwned = 'room_owned';
  static const _kEquipped = 'room_equipped';

  Future<RoomState> getState() async {
    final prefs = await SharedPreferences.getInstance();
    final owned = (prefs.getStringList(_kOwned) ?? const <String>[]).toSet();
    final equipped = <RoomSlot, String>{};
    final raw = prefs.getString(_kEquipped);
    if (raw != null && raw.isNotEmpty) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        for (final s in RoomSlot.values) {
          final v = m[s.name];
          if (v is String) equipped[s] = v;
        }
      } catch (_) {}
    }
    return RoomState(owned: owned, equipped: equipped);
  }

  Future<void> _saveEquipped(
      SharedPreferences prefs, Map<RoomSlot, String> equipped) async {
    await prefs.setString(
      _kEquipped,
      jsonEncode({for (final e in equipped.entries) e.key.name: e.value}),
    );
  }

  /// ใส่ไอเทมที่เป็นเจ้าของแล้ว
  Future<void> equip(RoomItem item) async {
    final state = await getState();
    if (!state.isOwned(item)) return;
    final prefs = await SharedPreferences.getInstance();
    final equipped = Map<RoomSlot, String>.from(state.equipped);
    equipped[item.slot] = item.id;
    await _saveEquipped(prefs, equipped);
  }

  /// แลกไอเทมด้วยคะแนน (ยังไม่ใส่ — ให้ผู้เรียกสั่ง equip ต่อ)
  Future<RoomBuyResult> buy(RoomItem item) async {
    final state = await getState();
    if (state.isOwned(item)) return RoomBuyResult.alreadyOwned;
    final ok = await CheckInService.instance.spendPoints(item.cost);
    if (!ok) return RoomBuyResult.notEnoughPoints;
    final prefs = await SharedPreferences.getInstance();
    final owned = {...state.owned, item.id};
    await prefs.setStringList(_kOwned, owned.toList());
    return RoomBuyResult.ok;
  }
}
