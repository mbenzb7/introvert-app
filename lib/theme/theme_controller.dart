import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_palette.dart';
import 'app_themes.dart';

/// เก็บ/สลับธีมของแอป (โหมดสว่าง-มืด + ชุดสี) และธีมที่แลกคะแนนปลดล็อกแล้ว
class ThemeController extends ChangeNotifier {
  ThemeController._();
  static final ThemeController instance = ThemeController._();

  static const _kMode = 'theme_mode'; // system | light | dark
  static const _kTheme = 'theme_id';
  // v2: เริ่มรายการธีมที่แลกแล้วใหม่ (ของเดิมมีธีมที่ถูกปลดล็อกอัตโนมัติจากช่วงทดสอบแบบฟรีปนอยู่)
  static const _kUnlocked = 'theme_unlocked_v2';

  ThemeMode _mode = ThemeMode.system;
  String _themeId = AppThemes.defaultId;
  Set<String> _unlocked = {};

  ThemeMode get mode => _mode;
  String get themeId => _themeId;
  AppThemeDef get theme => AppThemes.byId(_themeId);

  /// ช่วงทดลองสี: true = ทุกธีมใช้ได้ฟรี (ราคายังอยู่ครบ ตั้งเป็น false เพื่อเปิดระบบแลกคะแนน)
  static const bool unlockAllForTesting = false;

  bool isUnlocked(String id) =>
      unlockAllForTesting ||
      id == AppThemes.defaultId ||
      AppThemes.byId(id).cost == 0 ||
      _unlocked.contains(id);

  Brightness get brightness {
    switch (_mode) {
      case ThemeMode.light:
        return Brightness.light;
      case ThemeMode.dark:
        return Brightness.dark;
      case ThemeMode.system:
        return WidgetsBinding.instance.platformDispatcher.platformBrightness;
    }
  }

  AppPalette get palette => theme.paletteFor(brightness);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    switch (prefs.getString(_kMode)) {
      case 'light':
        _mode = ThemeMode.light;
        break;
      case 'dark':
        _mode = ThemeMode.dark;
        break;
      default:
        _mode = ThemeMode.system;
    }
    final saved = prefs.getString(_kTheme) ?? AppThemes.defaultId;
    _unlocked = (prefs.getStringList(_kUnlocked) ?? const <String>[]).toSet();
    // ธีมที่เลือกไว้แต่ยังไม่ได้แลก (เช่น ราคาเปลี่ยนหลังเลือก) ให้กลับไปธีมตั้งต้น
    final id = AppThemes.exists(saved) ? saved : AppThemes.defaultId;
    _themeId = isUnlocked(id) ? id : AppThemes.defaultId;
  }

  /// โหลดค่าจากเครื่องใหม่แล้วแจ้งให้แอปวาดใหม่ (ใช้หลังซิงค์ข้อมูลจากบัญชี)
  Future<void> reload() async {
    await load();
    notifyListeners();
  }

  Future<void> setMode(ThemeMode m) async {
    _mode = m;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kMode, m.name);
    notifyListeners();
  }

  Future<bool> select(String id) async {
    if (!AppThemes.exists(id) || !isUnlocked(id)) return false;
    _themeId = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTheme, id);
    notifyListeners();
    return true;
  }

  /// บันทึกว่าปลดล็อกธีมแล้ว (การหักคะแนนทำที่ CheckInService ก่อนเรียกตรงนี้)
  Future<void> markUnlocked(String id) async {
    _unlocked.add(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kUnlocked, _unlocked.toList());
    notifyListeners();
  }

  /// ให้ระบบเรียกเมื่อโหมดสว่าง/มืดของเครื่องเปลี่ยน (ใช้เฉพาะโหมดตามระบบ)
  void refreshFromSystem() {
    if (_mode == ThemeMode.system) notifyListeners();
  }
}
