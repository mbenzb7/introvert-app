import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// ค่าตั้งต้นที่ผู้ใช้ปรับเองได้ของ Social Energy Tracker
class SocialEnergySettings {
  /// พลังงานที่ลดลงต่อการเข้าสังคม 1 ครั้ง (0.05 - 0.30)
  final double dropPerInteraction;

  /// เวลาพักที่แนะนำหลังเข้าสังคมครั้งแรก (นาที)
  final int firstRestMinutes;

  /// เวลาพักที่เพิ่มขึ้นต่อการเข้าสังคมแต่ละครั้งถัดไป (นาที)
  final int extraRestMinutes;

  /// เวลาพักที่แนะนำสูงสุด (นาที)
  final int maxRestMinutes;

  const SocialEnergySettings({
    required this.dropPerInteraction,
    required this.firstRestMinutes,
    required this.extraRestMinutes,
    required this.maxRestMinutes,
  });

  static const defaults = SocialEnergySettings(
    dropPerInteraction: 0.12,
    firstRestMinutes: 15,
    extraRestMinutes: 5,
    maxRestMinutes: 45,
  );

  SocialEnergySettings copyWith({
    double? dropPerInteraction,
    int? firstRestMinutes,
    int? extraRestMinutes,
    int? maxRestMinutes,
  }) {
    return SocialEnergySettings(
      dropPerInteraction: dropPerInteraction ?? this.dropPerInteraction,
      firstRestMinutes: firstRestMinutes ?? this.firstRestMinutes,
      extraRestMinutes: extraRestMinutes ?? this.extraRestMinutes,
      maxRestMinutes: maxRestMinutes ?? this.maxRestMinutes,
    );
  }

  /// เวลาพักที่แนะนำเมื่อเข้าสังคมมาแล้ว [count] ครั้งวันนี้
  int restMinutesFor(int count) {
    if (count <= 0) return 0;
    final minutes = firstRestMinutes + (count - 1) * extraRestMinutes;
    return minutes > maxRestMinutes ? maxRestMinutes : minutes;
  }
}

/// เก็บและคำนวณข้อมูล "พลังงานทางสังคม" ของผู้ใช้ โดยเก็บแบบ local
/// ด้วย shared_preferences และรีเซ็ตใหม่ทุกวัน (เทียบวันที่ปัจจุบันกับ
/// วันที่บันทึกล่าสุด)
///
/// แนวคิด: ผู้ใช้เริ่มต้นวันด้วยพลังงาน 100% ทุกครั้งที่กด "บันทึกการเข้าสังคม"
/// (เช่น คุยกับคนอื่น, ไปงานสังคม, ประชุม ฯลฯ) พลังงานจะลดลงทีละระดับ
/// และระบบจะคำนวณ "เวลาพักที่แนะนำ" ตามจำนวนครั้งที่เข้าสังคมในวันนั้น
///
/// นอกจากสถานะของ "วันนี้" ยังเก็บประวัติจำนวนครั้งเข้าสังคมรายวัน
/// (เริ่มเก็บตั้งแต่เวอร์ชันที่มีหน้าโปรไฟล์ — ข้อมูลก่อนหน้านั้นไม่มีประวัติ)
class SocialEnergyService {
  SocialEnergyService._();
  static final SocialEnergyService instance = SocialEnergyService._();

  static const _keyDate = 'social_energy_date';
  static const _keyPercent = 'social_energy_percent';
  static const _keyCount = 'social_energy_interaction_count';
  static const _keyHistory = 'social_energy_history';
  static const _keyGoodDays = 'social_energy_good_days';

  /// พลังงานตอนจบวันต้องมากกว่าค่านี้ถึงนับเป็น "วันที่พลังงานดี"
  static const double goodDayThreshold = 0.70;

  static const _keyDrop = 'social_energy_setting_drop';
  static const _keyFirstRest = 'social_energy_setting_first_rest';
  static const _keyExtraRest = 'social_energy_setting_extra_rest';
  static const _keyMaxRest = 'social_energy_setting_max_rest';

  static const double _startPercent = 1.0;
  static const double _minPercent = 0.0;

  static String keyFor(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _todayKey() => keyFor(DateTime.now());

  // ---------------- ตั้งค่า ----------------

  Future<SocialEnergySettings> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    const d = SocialEnergySettings.defaults;
    return SocialEnergySettings(
      dropPerInteraction: prefs.getDouble(_keyDrop) ?? d.dropPerInteraction,
      firstRestMinutes: prefs.getInt(_keyFirstRest) ?? d.firstRestMinutes,
      extraRestMinutes: prefs.getInt(_keyExtraRest) ?? d.extraRestMinutes,
      maxRestMinutes: prefs.getInt(_keyMaxRest) ?? d.maxRestMinutes,
    );
  }

  Future<void> saveSettings(SocialEnergySettings s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyDrop, s.dropPerInteraction);
    await prefs.setInt(_keyFirstRest, s.firstRestMinutes);
    await prefs.setInt(_keyExtraRest, s.extraRestMinutes);
    await prefs.setInt(_keyMaxRest, s.maxRestMinutes);
  }

  Future<void> resetSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyDrop);
    await prefs.remove(_keyFirstRest);
    await prefs.remove(_keyExtraRest);
    await prefs.remove(_keyMaxRest);
  }

  // ---------------- ประวัติ ----------------

  /// จำนวนครั้งที่เข้าสังคมในแต่ละวัน (key: yyyy-MM-dd) เฉพาะวันที่มีการบันทึก
  Future<Map<String, int>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final history = _readHistory(prefs);

    // ของวันนี้ที่บันทึกไว้ก่อนเริ่มเก็บประวัติ ให้นับรวมด้วย
    final today = _todayKey();
    if (prefs.getString(_keyDate) == today) {
      final todayCount = prefs.getInt(_keyCount) ?? 0;
      if (todayCount > (history[today] ?? 0)) history[today] = todayCount;
    }
    return history;
  }

  Map<String, int> _readHistory(SharedPreferences prefs) {
    final raw = prefs.getString(_keyHistory);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  /// จำนวนวัน (ที่จบแล้ว) ที่พลังงานเหลือเกิน 70% — วันไม่ต้องติดกัน
  /// นับเฉพาะวันที่เปิดแอป และวันนี้จะถูกนับเมื่อเข้าสู่วันถัดไป
  Future<int> getGoodDaysCount() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_keyGoodDays) ?? const <String>[]).length;
  }

  // ---------------- สถานะของวันนี้ ----------------

  /// อ่านค่าปัจจุบัน พร้อมรีเซ็ตให้เป็นวันใหม่ถ้าจำเป็น
  Future<SocialEnergyState> getState() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = await getSettings();
    final savedDate = prefs.getString(_keyDate);
    final today = _todayKey();

    if (savedDate != today) {
      // วันใหม่ -> ปิดบัญชีวันก่อนหน้า: ถ้าพลังงานตอนจบวันเกิน 70% นับเป็น 1 วันดี
      if (savedDate != null) {
        final lastPercent = prefs.getDouble(_keyPercent) ?? _startPercent;
        if (lastPercent > goodDayThreshold) {
          final days = (prefs.getStringList(_keyGoodDays) ?? <String>[]).toSet()
            ..add(savedDate);
          await prefs.setStringList(_keyGoodDays, days.toList());
        }
      }
      // รีเซ็ตพลังงานกลับเต็ม
      await prefs.setString(_keyDate, today);
      await prefs.setDouble(_keyPercent, _startPercent);
      await prefs.setInt(_keyCount, 0);
      return SocialEnergyState(
        percent: _startPercent,
        interactionCount: 0,
        recommendedRestMinutes: settings.restMinutesFor(0),
      );
    }

    final percent = prefs.getDouble(_keyPercent) ?? _startPercent;
    final count = prefs.getInt(_keyCount) ?? 0;
    return SocialEnergyState(
      percent: percent,
      interactionCount: count,
      recommendedRestMinutes: settings.restMinutesFor(count),
    );
  }

  /// บันทึกว่าผู้ใช้เพิ่งมีการเข้าสังคม 1 ครั้ง -> ลดพลังงานลงและเพิ่มตัวนับ
  Future<SocialEnergyState> logInteraction() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = await getSettings();
    final current = await getState(); // จะรีเซ็ตให้ถ้าข้ามวันแล้ว

    final newCount = current.interactionCount + 1;
    final newPercent = (current.percent - settings.dropPerInteraction)
        .clamp(_minPercent, _startPercent)
        .toDouble();

    await prefs.setString(_keyDate, _todayKey());
    await prefs.setDouble(_keyPercent, newPercent);
    await prefs.setInt(_keyCount, newCount);

    // บันทึกประวัติรายวัน (เก็บย้อนหลังไม่เกิน ~400 วัน)
    final history = _readHistory(prefs);
    history[_todayKey()] = newCount;
    if (history.length > 400) {
      final keys = history.keys.toList()..sort();
      for (final k in keys.take(history.length - 400)) {
        history.remove(k);
      }
    }
    await prefs.setString(_keyHistory, jsonEncode(history));

    return SocialEnergyState(
      percent: newPercent,
      interactionCount: newCount,
      recommendedRestMinutes: settings.restMinutesFor(newCount),
    );
  }

  /// รีเซ็ตพลังงานกลับเต็ม 100% ด้วยมือ (เช่น ปุ่ม "ฉันพักแล้ว")
  Future<SocialEnergyState> resetToFull() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = await getSettings();
    await prefs.setString(_keyDate, _todayKey());
    await prefs.setDouble(_keyPercent, _startPercent);
    final count = prefs.getInt(_keyCount) ?? 0;
    return SocialEnergyState(
      percent: _startPercent,
      interactionCount: count,
      recommendedRestMinutes: settings.restMinutesFor(count),
    );
  }
}

class SocialEnergyState {
  final double percent; // 0.0 - 1.0
  final int interactionCount;

  /// เวลาพักที่แนะนำ (นาที) คำนวณจากการตั้งค่าและจำนวนครั้งที่เข้าสังคมวันนี้
  final int recommendedRestMinutes;

  const SocialEnergyState({
    required this.percent,
    required this.interactionCount,
    this.recommendedRestMinutes = 0,
  });

  /// ข้อความสถานะ เปลี่ยนตามเปอร์เซ็นต์พลังงาน (ค่อยๆ ลดความ "สดใส" ลงตามระดับ)
  String get statusMessage {
    final pct = (percent * 100).round();
    if (pct >= 80) {
      return 'พลังงานเต็มเปี่ยม พร้อมลุยเข้าสังคมได้เลย';
    }
    if (pct >= 60) {
      return 'พลังงานยังดี คุยหรือทำกิจกรรมได้สบายๆ';
    }
    if (pct >= 40) {
      return 'พลังงานเหลือครึ่งๆ เริ่มหาจังหวะพักสั้นๆ ได้แล้ว';
    }
    if (pct >= 20) {
      return 'พลังงานเริ่มต่ำ ควรลดกิจกรรมสังคมและหาที่สงบพัก';
    }
    if (pct > 0) {
      return 'พลังงานต่ำมาก รีบหาที่เงียบๆ พักก่อนเข้าสังคมต่อ';
    }
    return 'พลังงานหมดแล้ว รีบกลับไปอยู่ใน safe zone ด่วนๆ';
  }
}
