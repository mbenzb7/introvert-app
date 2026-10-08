import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// ระบบเช็คอินรายวัน + สะสมคะแนน (เก็บในเครื่องด้วย shared_preferences)
///
/// กติกา:
/// - เช็คอินได้วันละ 1 ครั้ง
/// - คะแนนต่อวันขึ้นกับจำนวนวันต่อเนื่อง (streak):
///   วันที่ 1-10 = 1 คะแนน, 11-20 = 2 คะแนน, 21-30 = 3 คะแนน ... สูงสุด 5 คะแนน/วัน
/// - ถ้าขาดไป 1 วันขึ้นไป streak จะเริ่มนับใหม่ (คะแนนสะสมไม่หาย)
class CheckInService {
  CheckInService._();
  static final CheckInService instance = CheckInService._();

  static const _keyPoints = 'checkin_points';
  static const _keyStreak = 'checkin_streak';
  static const _keyLastDate = 'checkin_last_date';
  static const _keyHistory = 'checkin_history';
  static const _keyLongest = 'checkin_longest_streak';

  static const int daysPerTier = 10;
  static const int maxPointsPerDay = 5;

  /// คะแนนที่ได้ในวันที่ [streak] ของการเช็คอินต่อเนื่อง (นับวันนี้เป็นวันที่ streak)
  static int pointsForStreakDay(int streak) {
    final tier = 1 + (streak - 1) ~/ daysPerTier;
    return tier > maxPointsPerDay ? maxPointsPerDay : tier;
  }

  static String keyFor(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String todayKey() => keyFor(DateTime.now());

  Future<CheckInState> getState() async {
    final prefs = await SharedPreferences.getInstance();
    final points = prefs.getInt(_keyPoints) ?? 0;
    final lastDate = prefs.getString(_keyLastDate);
    var streak = prefs.getInt(_keyStreak) ?? 0;
    final history = _readHistory(prefs);

    // ถ้าขาดเกิน 1 วัน streak ที่แสดงต้องเป็น 0 (ยังไม่เขียนทับจนกว่าจะเช็คอินใหม่)
    final today = todayKey();
    final yesterday = keyFor(DateTime.now().subtract(const Duration(days: 1)));
    if (lastDate != today && lastDate != yesterday) streak = 0;

    final storedLongest = prefs.getInt(_keyLongest) ?? 0;

    return CheckInState(
      points: points,
      streak: streak,
      longestStreak: storedLongest > streak ? storedLongest : streak,
      checkedInToday: lastDate == today,
      history: history,
    );
  }

  /// เช็คอินวันนี้ คืนค่าผลลัพธ์ (ถ้าเช็คอินไปแล้วจะไม่ได้คะแนนซ้ำ)
  Future<CheckInResult> checkIn() async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getState();
    if (current.checkedInToday) {
      return CheckInResult(state: current, earned: 0, alreadyCheckedIn: true);
    }

    final newStreak = current.streak + 1;
    final earned = pointsForStreakDay(newStreak);

    final history = [...current.history, todayKey()];
    // เก็บย้อนหลังแค่ 60 วันล่าสุดพอ
    final trimmed =
        history.length > 60 ? history.sublist(history.length - 60) : history;

    await prefs.setInt(_keyPoints, current.points + earned);
    await prefs.setInt(_keyStreak, newStreak);
    final longest = newStreak > current.longestStreak ? newStreak : current.longestStreak;
    await prefs.setInt(_keyLongest, longest);
    await prefs.setString(_keyLastDate, todayKey());
    await prefs.setString(_keyHistory, jsonEncode(trimmed));

    return CheckInResult(
      state: CheckInState(
        points: current.points + earned,
        streak: newStreak,
        longestStreak: longest,
        checkedInToday: true,
        history: trimmed,
      ),
      earned: earned,
      alreadyCheckedIn: false,
    );
  }

  /// เพิ่มคะแนนสะสม (เช่น โบนัสจาก Badge)
  Future<void> addPoints(int amount) async {
    if (amount <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyPoints, (prefs.getInt(_keyPoints) ?? 0) + amount);
  }

  /// หักคะแนนสะสม (เช่น แลกธีม) คืน true ถ้าคะแนนพอและหักสำเร็จ
  Future<bool> spendPoints(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final points = prefs.getInt(_keyPoints) ?? 0;
    if (amount < 0 || points < amount) return false;
    await prefs.setInt(_keyPoints, points - amount);
    return true;
  }

  /// ล้างข้อมูลเช็คอินทั้งหมด (คะแนน, streak, ประวัติ) — ใช้ตอนทดสอบเท่านั้น
  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyPoints);
    await prefs.remove(_keyStreak);
    await prefs.remove(_keyLastDate);
    await prefs.remove(_keyHistory);
    await prefs.remove(_keyLongest);
  }

  List<String> _readHistory(SharedPreferences prefs) {
    final raw = prefs.getString(_keyHistory);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).cast<String>();
    } catch (_) {
      return [];
    }
  }
}

class CheckInState {
  final int points;
  final int streak;
  final int longestStreak; // streak ที่ยาวที่สุดเท่าที่เคยทำได้
  final bool checkedInToday;
  final List<String> history; // วันที่ที่เช็คอิน รูปแบบ yyyy-MM-dd

  const CheckInState({
    required this.points,
    required this.streak,
    required this.longestStreak,
    required this.checkedInToday,
    required this.history,
  });

  bool checkedInOn(DateTime d) => history.contains(CheckInService.keyFor(d));
}

class CheckInResult {
  final CheckInState state;
  final int earned;
  final bool alreadyCheckedIn;

  const CheckInResult({
    required this.state,
    required this.earned,
    required this.alreadyCheckedIn,
  });
}
