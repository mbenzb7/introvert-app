import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// เก็บบันทึกประจำวัน (journal) แบบ local ด้วย shared_preferences
/// เก็บเป็น Map<วันที่ (yyyy-MM-dd), ข้อความ> encode เป็น JSON string เดียว
class JournalService {
  JournalService._();
  static final JournalService instance = JournalService._();

  static const _key = 'journal_entries';

  String todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<Map<String, String>> _readAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, v as String));
  }

  Future<void> _writeAll(Map<String, String> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(entries));
  }

  /// บันทึก/อัปเดตข้อความของวันที่ระบุ (ลบทิ้งถ้าข้อความว่าง)
  Future<void> saveEntry(String dateKey, String text) async {
    final entries = await _readAll();
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      entries.remove(dateKey);
    } else {
      entries[dateKey] = trimmed;
    }
    await _writeAll(entries);
  }

  Future<String?> getEntry(String dateKey) async {
    final entries = await _readAll();
    return entries[dateKey];
  }

  /// สถิติการเขียนบันทึก: จำนวนวันที่มีบันทึก, streak ปัจจุบัน และ streak ที่ยาวที่สุด
  /// streak ปัจจุบันนับต่อเนื่องย้อนจากวันนี้ (ถ้ายังไม่ได้เขียนวันนี้ นับจากเมื่อวานได้)
  Future<JournalStats> getStats() async {
    final entries = await _readAll();
    final days = <DateTime>{};
    for (final k in entries.keys) {
      final parts = k.split('-');
      if (parts.length != 3) continue;
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y == null || m == null || d == null) continue;
      days.add(DateTime.utc(y, m, d));
    }

    // streak ที่ยาวที่สุด
    final sorted = days.toList()..sort();
    var longest = 0;
    var run = 0;
    DateTime? prev;
    for (final day in sorted) {
      if (prev != null && day.difference(prev).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > longest) longest = run;
      prev = day;
    }

    // streak ปัจจุบัน
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    var cursor = days.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    var current = 0;
    while (days.contains(cursor)) {
      current++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return JournalStats(
      totalEntries: days.length,
      currentStreak: current,
      longestStreak: longest,
    );
  }

  /// ลบบันทึกทั้งหมด (ย้อนกลับไม่ได้)
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  /// รวมบันทึกทั้งหมดเป็นข้อความธรรมดา เรียงจากเก่าไปใหม่ (ใช้ส่งออก/คัดลอก)
  Future<String> exportAsText() async {
    final entries = await _readAll();
    final keys = entries.keys.toList()..sort();
    final buffer = StringBuffer('บันทึกประจำวัน — Introvert App\n');
    for (final k in keys) {
      buffer
        ..writeln()
        ..writeln(k)
        ..writeln(entries[k]);
    }
    return buffer.toString().trimRight();
  }

  /// คืนรายการบันทึกทั้งหมด เรียงจากวันที่ล่าสุดไปเก่าสุด
  Future<List<MapEntry<String, String>>> getAllEntriesSorted() async {
    final entries = await _readAll();
    final list = entries.entries.toList();
    list.sort((a, b) => b.key.compareTo(a.key));
    return list;
  }
}

class JournalStats {
  final int totalEntries;
  final int currentStreak;
  final int longestStreak;

  const JournalStats({
    required this.totalEntries,
    required this.currentStreak,
    required this.longestStreak,
  });
}
