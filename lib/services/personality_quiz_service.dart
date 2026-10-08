import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// ทำแบบทดสอบซ้ำได้ทุกกี่วัน (นับจากวันที่ทำเสร็จครั้งล่าสุด)
const int kQuizRetakeIntervalDays = 30;

const List<String> _thaiMonths = [
  'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
  'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
];

/// ผลแบบทดสอบ Introvert–Extrovert ล่าสุด (เก็บในเครื่อง)
class PersonalityResult {
  final int percent; // % Introvert
  final String takenAt; // yyyy-MM-dd

  const PersonalityResult({required this.percent, required this.takenAt});

  /// วันที่ทำ (เฉพาะวัน ไม่รวมเวลา) — ถ้า parse ไม่ได้ ถือว่าทำนานแล้ว
  DateTime get takenDate {
    final p = takenAt.split('-');
    if (p.length == 3) {
      final y = int.tryParse(p[0]);
      final m = int.tryParse(p[1]);
      final d = int.tryParse(p[2]);
      if (y != null && m != null && d != null) return DateTime.utc(y, m, d);
    }
    return DateTime.utc(2000, 1, 1);
  }

  /// จำนวนวันที่ผ่านไปตั้งแต่ทำครั้งล่าสุด
  int get daysSinceTaken {
    final n = DateTime.now();
    return DateTime.utc(n.year, n.month, n.day).difference(takenDate).inDays;
  }

  /// จำนวนวันที่ต้องรออีกก่อนทำใหม่ได้ (0 = ทำได้แล้ว)
  int get daysUntilRetake {
    final left = kQuizRetakeIntervalDays - daysSinceTaken;
    return left > 0 ? left : 0;
  }

  bool get canRetake => daysUntilRetake == 0;

  /// วันที่ทำใหม่ได้ เช่น "7 พ.ย. 2569"
  String get nextAvailableLabel {
    final d = takenDate.add(const Duration(days: kQuizRetakeIntervalDays));
    return '${d.day} ${_thaiMonths[d.month - 1]} ${d.year + 543}';
  }
}

class PersonalityQuizService {
  PersonalityQuizService._();
  static final PersonalityQuizService instance = PersonalityQuizService._();

  static const _key = 'personality_quiz_result';
  static const _keyCount = 'personality_quiz_count';

  Future<PersonalityResult?> getResult() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return PersonalityResult(
        percent: (m['percent'] as num).toInt(),
        takenAt: m['takenAt'] as String,
      );
    } catch (_) {
      return null;
    }
  }

  /// บันทึกผลเมื่อทำแบบทดสอบ "เสร็จ" เท่านั้น (เลิกกลางทางไม่นับ จึงไม่เสียสิทธิ์)
  /// จำนวนครั้งที่ทำแบบทดสอบจนจบ (ถ้าเคยทำก่อนเริ่มนับ ถือว่าอย่างน้อย 1 ครั้ง)
  Future<int> getTakenCount() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getInt(_keyCount) ?? 0;
    if (stored == 0 && prefs.getString(_key) != null) return 1;
    return stored;
  }

  Future<PersonalityResult> saveResult(int percent) async {
    final prefs = await SharedPreferences.getInstance();
    final n = DateTime.now();
    final date =
        '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
    await prefs.setString(_key, jsonEncode({'percent': percent, 'takenAt': date}));
    await prefs.setInt(_keyCount, (await getTakenCount()) + 1);
    return PersonalityResult(percent: percent, takenAt: date);
  }
}
