import 'package:shared_preferences/shared_preferences.dart';

/// เก็บและคำนวณข้อมูล "พลังงานทางสังคม" ของผู้ใช้ โดยเก็บแบบ local
/// ด้วย shared_preferences และรีเซ็ตใหม่ทุกวัน (เทียบวันที่ปัจจุบันกับ
/// วันที่บันทึกล่าสุด)
///
/// แนวคิด: ผู้ใช้เริ่มต้นวันด้วยพลังงาน 100% ทุกครั้งที่กด "บันทึกว่าเพิ่งเข้าสังคมมา"
/// (เช่น คุยกับคนอื่น, ไปงานสังคม, ประชุม ฯลฯ) พลังงานจะลดลงทีละระดับ
/// และระบบจะคำนวณ "เวลาพักที่แนะนำ" ตามจำนวนครั้งที่เข้าสังคมในวันนั้น
class SocialEnergyService {
  SocialEnergyService._();
  static final SocialEnergyService instance = SocialEnergyService._();

  static const _keyDate = 'social_energy_date';
  static const _keyPercent = 'social_energy_percent';
  static const _keyCount = 'social_energy_interaction_count';

  static const double _startPercent = 1.0;
  static const double _dropPerInteraction = 0.12;
  static const double _minPercent = 0.0;

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// อ่านค่าปัจจุบัน พร้อมรีเซ็ตให้เป็นวันใหม่ถ้าจำเป็น
  Future<SocialEnergyState> getState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString(_keyDate);
    final today = _todayKey();

    if (savedDate != today) {
      // วันใหม่ -> รีเซ็ตพลังงานกลับเต็ม
      await prefs.setString(_keyDate, today);
      await prefs.setDouble(_keyPercent, _startPercent);
      await prefs.setInt(_keyCount, 0);
      return const SocialEnergyState(percent: _startPercent, interactionCount: 0);
    }

    final percent = prefs.getDouble(_keyPercent) ?? _startPercent;
    final count = prefs.getInt(_keyCount) ?? 0;
    return SocialEnergyState(percent: percent, interactionCount: count);
  }

  /// บันทึกว่าผู้ใช้เพิ่งมีการเข้าสังคม 1 ครั้ง -> ลดพลังงานลงและเพิ่มตัวนับ
  Future<SocialEnergyState> logInteraction() async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getState(); // จะรีเซ็ตให้ถ้าข้ามวันแล้ว

    final newCount = current.interactionCount + 1;
    final newPercent =
        (current.percent - _dropPerInteraction).clamp(_minPercent, _startPercent);

    await prefs.setString(_keyDate, _todayKey());
    await prefs.setDouble(_keyPercent, newPercent);
    await prefs.setInt(_keyCount, newCount);

    return SocialEnergyState(percent: newPercent, interactionCount: newCount);
  }

  /// รีเซ็ตพลังงานกลับเต็ม 100% ด้วยมือ (เช่น ปุ่ม "ฉันพักแล้ว")
  Future<SocialEnergyState> resetToFull() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDate, _todayKey());
    await prefs.setDouble(_keyPercent, _startPercent);
    final count = prefs.getInt(_keyCount) ?? 0;
    return SocialEnergyState(percent: _startPercent, interactionCount: count);
  }
}

class SocialEnergyState {
  final double percent; // 0.0 - 1.0
  final int interactionCount;

  const SocialEnergyState({
    required this.percent,
    required this.interactionCount,
  });

  /// เวลาพักที่แนะนำ (นาที) — คำนวณง่ายๆ จากจำนวนครั้งที่เข้าสังคมวันนี้
  /// ยิ่งเข้าสังคมมาก ยิ่งควรพักนานขึ้น (ขั้นต่ำ 5 นาที, เพิ่มทีละ 5 นาทีต่อครั้ง สูงสุด 45 นาที)
  int get recommendedRestMinutes {
    if (interactionCount == 0) return 0;
    final minutes = 5 + (interactionCount - 1) * 5;
    return minutes.clamp(5, 45);
  }

  String get statusMessage {
    if (interactionCount == 0) {
      return 'วันนี้ยังไม่มีการเข้าสังคม พลังงานเต็มพร้อมลุย';
    }
    if (percent > 0.6) {
      return 'เหลือพอสำหรับกิจกรรมเบาๆ ก่อนควรพัก';
    }
    if (percent > 0.3) {
      return 'พลังงานเริ่มลดลง ลองหาเวลาพักสักครู่';
    }
    if (percent > 0) {
      return 'พลังงานต่ำมาก ควรหาที่สงบๆ พักก่อนเข้าสังคมต่อ';
    }
    return 'พลังงานหมดแล้ว รีบกลับไปอยู่ใน safe zone ด่วนๆ';
  }
}
