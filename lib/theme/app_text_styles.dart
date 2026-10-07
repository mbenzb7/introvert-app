import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Noto Serif Thai — ใช้กับข้อความที่ต้องการความรู้สึกอบอุ่น/เป็นส่วนตัว
  static TextStyle get greeting => GoogleFonts.notoSerifThai(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.textStrong,
        height: 1.3,
      );

  static TextStyle get energyStatus => GoogleFonts.notoSerifThai(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: AppColors.textOnDarkMuted,
        height: 1.4,
      );

  static TextStyle get journalQuestion => GoogleFonts.notoSerifThai(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.textStrong,
        height: 1.4,
      );

  // IBM Plex Sans Thai — ใช้กับ UI ทั่วไป
  static TextStyle get eyebrow => GoogleFonts.ibmPlexSansThai(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
        color: AppColors.textMuted,
      );

  static TextStyle get sectionHeading => GoogleFonts.ibmPlexSansThai(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.textStrong,
      );

  static TextStyle get body => GoogleFonts.ibmPlexSansThai(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColors.textMuted,
        height: 1.4,
      );

  static TextStyle get cardTitle => GoogleFonts.ibmPlexSansThai(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textOnDark,
      );

  static TextStyle get navLabel => GoogleFonts.ibmPlexSansThai(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: AppColors.textMuted,
      );
}
