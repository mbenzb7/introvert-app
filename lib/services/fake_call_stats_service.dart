import 'package:shared_preferences/shared_preferences.dart';

/// นับจำนวนครั้งที่กดโทรปลอม (ใช้กับ Badge)
class FakeCallStatsService {
  FakeCallStatsService._();
  static final FakeCallStatsService instance = FakeCallStatsService._();

  static const _key = 'fake_call_total_count';

  Future<int> getTotal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_key) ?? 0;
  }

  Future<void> record() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, (prefs.getInt(_key) ?? 0) + 1);
  }
}
