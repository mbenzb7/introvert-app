import 'package:shared_preferences/shared_preferences.dart';
import '../data/articles.dart';

/// ทยอยปลดล็อกบทความจากคลัง: เปิดเพิ่มวันละ [Articles.perDay] บทความตามวันที่ในเครื่อง
/// (นับวันแรกที่ใช้ฟีเจอร์นี้เป็นวันที่ 1 และเปิดให้อ่านทันที)
class ArticleReleaseService {
  ArticleReleaseService._();
  static final ArticleReleaseService instance = ArticleReleaseService._();

  static const _key = 'articles_release_start';

  DateTime? _start;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      var parsed = saved == null ? null : DateTime.tryParse(saved);
      if (parsed == null) {
        final n = DateTime.now();
        parsed = DateTime(n.year, n.month, n.day);
        await prefs.setString(_key, parsed.toIso8601String());
      }
      _start = parsed;
    } catch (_) {
      final n = DateTime.now();
      _start = DateTime(n.year, n.month, n.day);
    }
  }

  DateTime get _startDate => _start ?? DateTime.now();

  /// บทความที่เปิดให้อ่านแล้ววันนี้
  List<Article> get visible => Articles.visible(_startDate, DateTime.now());

  /// บทความที่เพิ่งปลดล็อกวันนี้ (ไว้ทำป้าย "ใหม่")
  List<Article> get releasedToday {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final before = Articles.visible(_startDate, yesterday).length;
    final all = Articles.visible(_startDate, now);
    if (before >= all.length) return const [];
    return all.sublist(before);
  }

  /// ยังมีบทความที่รอปลดล็อกอีกไหม
  bool get hasMore => visible.length < Articles.all.length;
}
