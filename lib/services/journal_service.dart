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

  /// คืนรายการบันทึกทั้งหมด เรียงจากวันที่ล่าสุดไปเก่าสุด
  Future<List<MapEntry<String, String>>> getAllEntriesSorted() async {
    final entries = await _readAll();
    final list = entries.entries.toList();
    list.sort((a, b) => b.key.compareTo(a.key));
    return list;
  }
}
