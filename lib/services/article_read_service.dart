import 'package:shared_preferences/shared_preferences.dart';

/// จำบทความที่เปิดอ่านแล้ว (นับไม่ซ้ำ) ใช้กับ Badge
class ArticleReadService {
  ArticleReadService._();
  static final ArticleReadService instance = ArticleReadService._();

  static const _key = 'articles_read_ids';

  Future<int> getCount() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? const <String>[]).length;
  }

  Future<void> markRead(String articleId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = (prefs.getStringList(_key) ?? <String>[]).toSet();
    if (ids.add(articleId)) {
      await prefs.setStringList(_key, ids.toList());
    }
  }
}
