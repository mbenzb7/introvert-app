import 'package:flutter/material.dart';
import 'app_palette.dart';
import 'theme_controller.dart';

/// สีที่ใช้ทั้งแอป — ค่าจริงมาจากธีม/โหมดที่ผู้ใช้เลือก (ดู [ThemeController])
/// เป็น getter ธรรมดา (ไม่ใช่ const) เพื่อให้สลับธีมได้ทันที
class AppColors {
  AppColors._();

  static AppPalette get _p => ThemeController.instance.palette;

  static Color get canvas => _p.canvas;
  static Color get paper => _p.paper;
  static Color get paperSoft => _p.paperSoft;

  /// พื้นผิวการ์ดสีสว่าง (เดิมคือ Colors.white)
  static Color get card => _p.card;

  /// สีตัวอักษร/ไอคอนบนปุ่มสี berry
  static Color get onAccent => _p.onAccent;

  static Color get inkDeep => _p.inkDeep;
  static Color get inkDeep2 => _p.inkDeep2;

  static Color get slate => _p.slate;
  static Color get slateSoft => _p.slateSoft;

  static Color get berry => _p.berry;
  static Color get berrySoft => _p.berrySoft;

  static Color get gold => _p.gold;
  static Color get goldSoft => _p.goldSoft;

  static Color get textStrong => _p.textStrong;
  static Color get textMuted => _p.textMuted;

  static Color get textOnDark => _p.textOnDark;
  static Color get textOnDarkMuted => _p.textOnDarkMuted;
}
