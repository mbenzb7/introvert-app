import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// จำบทความที่เปิดอ่านแล้ว (นับไม่ซ้ำ) ใช้กับ Badge
class ArticleReadService {
  ArticleReadService._();
  static final ArticleReadService instance = ArticleReadService._();

  static const _key = 'articles_read_ids';

  /// id ของบทความที่อ่านแล้ว (ให้หน้ารายการฟังเพื่ออัปเดตป้าย "อ่านแล้ว" ทันที)
  final ValueNotifier<Set<String>> readIds = ValueNotifier(<String>{});

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    readIds.value = (prefs.getStringList(_key) ?? const <String>[]).toSet();
  }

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
    readIds.value = ids;
  }
}
