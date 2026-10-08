import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// นับจำนวนครั้งที่เปิดใช้ปุ่มฉุกเฉิน (เก็บรายวันในเครื่อง)
/// ใช้ดูภาพรวมว่าช่วงนี้ต้องพึ่งปุ่มนี้บ่อยแค่ไหน
class PanicStatsService {
  PanicStatsService._();
  static final PanicStatsService instance = PanicStatsService._();

  static const _key = 'panic_usage_history';

  static String _keyFor(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<Map<String, int>> _read(SharedPreferences prefs) async {
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  /// บันทึกว่าเปิดใช้ปุ่มฉุกเฉิน 1 ครั้ง (เรียกตอนเปิดหน้า)
  Future<void> record() async {
    final prefs = await SharedPreferences.getInstance();
    final history = await _read(prefs);
    final today = _keyFor(DateTime.now());
    history[today] = (history[today] ?? 0) + 1;
    await prefs.setString(_key, jsonEncode(history));
  }

  Future<PanicStats> getStats() async {
    final prefs = await SharedPreferences.getInstance();
    final history = await _read(prefs);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    int sumLast(int days) {
      var total = 0;
      for (var i = 0; i < days; i++) {
        total += history[_keyFor(today.subtract(Duration(days: i)))] ?? 0;
      }
      return total;
    }

    final total = history.values.fold<int>(0, (a, b) => a + b);
    return PanicStats(total: total, last7Days: sumLast(7), last30Days: sumLast(30));
  }
}

class PanicStats {
  final int total;
  final int last7Days;
  final int last30Days;

  const PanicStats({
    required this.total,
    required this.last7Days,
    required this.last30Days,
  });
}
