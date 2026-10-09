import 'package:flutter/material.dart' hide Text;
import 'package:flutter/material.dart' as m show Text;
import 'package:shared_preferences/shared_preferences.dart';
import 'en_dict.dart';

/// ภาษาของแอป: 'th' (ค่าเริ่มต้น) หรือ 'en'
/// ข้อความในโค้ดเขียนเป็นภาษาไทย แล้วแปลตอนแสดงผลด้วย [tr] / [Text] ของไฟล์นี้
class AppLang extends ChangeNotifier {
  AppLang._();
  static final AppLang instance = AppLang._();

  static const _key = 'app_language';
  static const supported = ['th', 'en'];

  String _code = 'th';
  String get code => _code;
  bool get isEn => _code == 'en';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      if (saved != null && supported.contains(saved)) _code = saved;
    } catch (_) {}
  }

  Future<void> set(String code) async {
    if (!supported.contains(code) || code == _code) return;
    _code = code;
    _cache.clear();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, code);
    } catch (_) {}
  }
}

final Map<String, String> _cache = {};

class _Pattern {
  final RegExp re;
  final String template;
  final int groups;
  _Pattern(this.re, this.template, this.groups);
}

List<_Pattern>? _patterns;

List<_Pattern> _buildPatterns() {
  final list = <_Pattern>[];
  final keys = kEnDict.keys.where((k) => k.contains('{}')).toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final k in keys) {
    final parts = k.split('{}');
    final src = '^${parts.map(RegExp.escape).join('([^\\n]+?)')}\$';
    list.add(_Pattern(RegExp(src), kEnDict[k]!, parts.length - 1));
  }
  return list;
}

String _translate(String s, int depth) {
  if (s.isEmpty || depth > 4) return s;
  final exact = kEnDict[s];
  if (exact != null) return exact;

  _patterns ??= _buildPatterns();
  for (final p in _patterns!) {
    final match = p.re.firstMatch(s);
    if (match == null) continue;
    final tParts = p.template.split('{}');
    if (tParts.length - 1 != p.groups) continue;
    final out = StringBuffer(tParts.first);
    for (var i = 0; i < p.groups; i++) {
      out.write(_translate(match.group(i + 1)!, depth + 1));
      out.write(tParts[i + 1]);
    }
    return out.toString();
  }

  if (s.contains('\n')) {
    return s.split('\n').map((l) => _translate(l, depth + 1)).join('\n');
  }
  if (s.length >= 2 && s.startsWith('"') && s.endsWith('"')) {
    return '"${_translate(s.substring(1, s.length - 1), depth + 1)}"';
  }
  if (s.contains(', ')) {
    return s.split(', ').map((l) => _translate(l, depth + 1)).join(', ');
  }
  return s;
}

/// แปลข้อความไทยเป็นภาษาที่เลือก (ถ้าไม่มีคำแปลจะคืนข้อความเดิม)
String tr(String s) {
  if (!AppLang.instance.isEn) return s;
  return _cache.putIfAbsent(s, () => _translate(s, 0));
}

/// แทน Text ของ Flutter: แปลข้อความอัตโนมัติตามภาษาที่เลือก
class Text extends StatelessWidget {
  const Text(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;

  @override
  Widget build(BuildContext context) {
    return m.Text(
      tr(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
    );
  }
}
