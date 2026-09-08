import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// ฟอนต์หลักสองตัว:
/// - Noto Serif Thai: ใช้กับหัวข้อ/greeting ให้ความรู้สึกอบอุ่น สงบ
/// - IBM Plex Sans Thai: ใช้กับ UI ทั่วไป อ่านง่าย
class AppTextStyles {
  AppTextStyles._();

  static TextStyle greeting = GoogleFonts.notoSerifThai(
    fontSize: 26,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: AppColors.textStrong,
  );

  static TextStyle energyStatus = GoogleFonts.notoSerifThai(
    fontSize: 19,
    fontWeight: FontWeight.w500,
    height: 1.45,
    color: AppColors.textOnDark,
  );

  static TextStyle journalQuestion = GoogleFonts.notoSerifThai(
    fontSize: 15.5,
    height: 1.5,
    color: AppColors.textStrong,
  );

  static TextStyle eyebrow = GoogleFonts.ibmPlexSansThai(
    fontSize: 14,
    color: AppColors.textMuted,
  );

  static TextStyle sectionHeading = GoogleFonts.ibmPlexSansThai(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textStrong,
  );

  static TextStyle body = GoogleFonts.ibmPlexSansThai(
    fontSize: 13,
    color: AppColors.textMuted,
  );

  static TextStyle cardTitle = GoogleFonts.ibmPlexSansThai(
    fontSize: 16.5,
    fontWeight: FontWeight.w600,
    color: AppColors.textOnDark,
  );

  static TextStyle navLabel = GoogleFonts.ibmPlexSansThai(
    fontSize: 11,
    color: AppColors.textMuted,
  );
}
