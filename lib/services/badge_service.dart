import 'dart:convert';
import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_messenger.dart';
import 'check_in_service.dart';
import 'article_read_service.dart';
import 'fake_call_stats_service.dart';
import 'journal_service.dart';
import 'social_energy_service.dart';
import 'panic_stats_service.dart';
import 'personality_quiz_service.dart';

enum BadgeGroup { checkIn, introvert, panic, fakeCall, energy, journal, quiz, article }

class BadgeDef {
  const BadgeDef({
    required this.id,
    required this.group,
    required this.threshold,
    required this.bonus,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String id;
  final BadgeGroup group;
  final int threshold;

  /// คะแนนโบนัสที่ได้ตอนปลดล็อก
  final int bonus;
  final String title;
  final String description;
  final IconData icon;
}

/// รายการ Badge ทั้งหมด
const List<BadgeDef> kBadges = [
  // เช็คอินต่อเนื่อง
  BadgeDef(id: 'ci_7', group: BadgeGroup.checkIn, threshold: 7, bonus: 5,
      title: 'สัปดาห์แรก', description: 'เช็คอินต่อเนื่อง 7 วัน',
      icon: Icons.local_fire_department_rounded),
  BadgeDef(id: 'ci_15', group: BadgeGroup.checkIn, threshold: 15, bonus: 10,
      title: 'ครึ่งเดือนสบายๆ', description: 'เช็คอินต่อเนื่อง 15 วัน',
      icon: Icons.whatshot_rounded),
  BadgeDef(id: 'ci_30', group: BadgeGroup.checkIn, threshold: 30, bonus: 20,
      title: 'ครบเดือน', description: 'เช็คอินต่อเนื่อง 30 วัน',
      icon: Icons.military_tech_rounded),
  BadgeDef(id: 'ci_60', group: BadgeGroup.checkIn, threshold: 60, bonus: 40,
      title: 'สองเดือนไม่มีขาด', description: 'เช็คอินต่อเนื่อง 60 วัน',
      icon: Icons.workspace_premium_rounded),
  BadgeDef(id: 'ci_180', group: BadgeGroup.checkIn, threshold: 180, bonus: 100,
      title: 'ครึ่งปีแห่งความสม่ำเสมอ', description: 'เช็คอินต่อเนื่อง 180 วัน',
      icon: Icons.emoji_events_rounded),
  BadgeDef(id: 'ci_360', group: BadgeGroup.checkIn, threshold: 360, bonus: 200,
      title: 'ครบหนึ่งปี', description: 'เช็คอินต่อเนื่อง 360 วัน',
      icon: Icons.diamond_rounded),
  BadgeDef(id: 'ci_540', group: BadgeGroup.checkIn, threshold: 540, bonus: 300,
      title: 'หนึ่งปีครึ่ง', description: 'เช็คอินต่อเนื่อง 540 วัน',
      icon: Icons.stars_rounded),
  BadgeDef(id: 'ci_720', group: BadgeGroup.checkIn, threshold: 720, bonus: 400,
      title: 'สองปีเต็ม', description: 'เช็คอินต่อเนื่อง 720 วัน',
      icon: Icons.celebration_rounded),
  BadgeDef(id: 'ci_1080', group: BadgeGroup.checkIn, threshold: 1080, bonus: 600,
      title: 'สามปีไม่ยอมแพ้', description: 'เช็คอินต่อเนื่อง 1080 วัน',
      icon: Icons.rocket_launch_rounded),
  BadgeDef(id: 'ci_1440', group: BadgeGroup.checkIn, threshold: 1440, bonus: 800,
      title: 'สี่ปีแห่งความมั่นคง', description: 'เช็คอินต่อเนื่อง 1440 วัน',
      icon: Icons.terrain_rounded),
  BadgeDef(id: 'ci_1825', group: BadgeGroup.checkIn, threshold: 1825, bonus: 1000,
      title: 'ห้าปีตำนาน', description: 'เช็คอินต่อเนื่อง 1825 วัน',
      icon: Icons.castle_rounded),
  // ความเป็น Introvert
  BadgeDef(id: 'in_60', group: BadgeGroup.introvert, threshold: 60, bonus: 5,
      title: 'เริ่มรักสงบ', description: 'ผลแบบทดสอบ Introvert ถึง 60%',
      icon: Icons.nightlight_round),
  BadgeDef(id: 'in_70', group: BadgeGroup.introvert, threshold: 70, bonus: 10,
      title: 'ใจเงียบ', description: 'ผลแบบทดสอบ Introvert ถึง 70%',
      icon: Icons.dark_mode_rounded),
  BadgeDef(id: 'in_80', group: BadgeGroup.introvert, threshold: 80, bonus: 15,
      title: 'นักพักใจ', description: 'ผลแบบทดสอบ Introvert ถึง 80%',
      icon: Icons.self_improvement_rounded),
  BadgeDef(id: 'in_90', group: BadgeGroup.introvert, threshold: 90, bonus: 20,
      title: 'ปรมาจารย์ความเงียบ', description: 'ผลแบบทดสอบ Introvert ถึง 90%',
      icon: Icons.psychology_rounded),
  BadgeDef(id: 'in_100', group: BadgeGroup.introvert, threshold: 100, bonus: 30,
      title: 'อินโทรเวิร์ตเต็มร้อย', description: 'ผลแบบทดสอบ Introvert ถึง 100%',
      icon: Icons.auto_awesome_rounded),
  // ปุ่มฉุกเฉิน (ให้ความหมายเชิงบวก: รู้จักถอยมาพัก)
  BadgeDef(id: 'pn_10', group: BadgeGroup.panic, threshold: 10, bonus: 5,
      title: 'รู้จักถอยมาพัก', description: 'ใช้ปุ่มฉุกเฉินครบ 10 ครั้ง',
      icon: Icons.shield_rounded),
  BadgeDef(id: 'pn_20', group: BadgeGroup.panic, threshold: 20, bonus: 10,
      title: 'ดูแลตัวเองเก่ง', description: 'ใช้ปุ่มฉุกเฉินครบ 20 ครั้ง',
      icon: Icons.health_and_safety_rounded),
  BadgeDef(id: 'pn_30', group: BadgeGroup.panic, threshold: 30, bonus: 15,
      title: 'เซฟโซนประจำ', description: 'ใช้ปุ่มฉุกเฉินครบ 30 ครั้ง',
      icon: Icons.cottage_rounded),
  BadgeDef(id: 'pn_50', group: BadgeGroup.panic, threshold: 50, bonus: 25,
      title: 'เซฟโซนมั่นคง', description: 'ใช้ปุ่มฉุกเฉินครบ 50 ครั้ง',
      icon: Icons.security_rounded),
  BadgeDef(id: 'pn_100', group: BadgeGroup.panic, threshold: 100, bonus: 50,
      title: 'ร้อยครั้งที่ใส่ใจตัวเอง', description: 'ใช้ปุ่มฉุกเฉินครบ 100 ครั้ง',
      icon: Icons.verified_user_rounded),
  BadgeDef(id: 'pn_200', group: BadgeGroup.panic, threshold: 200, bonus: 100,
      title: 'ผู้พิทักษ์พลังใจ', description: 'ใช้ปุ่มฉุกเฉินครบ 200 ครั้ง',
      icon: Icons.gpp_good_rounded),
  BadgeDef(id: 'pn_300', group: BadgeGroup.panic, threshold: 300, bonus: 150,
      title: 'ป้อมปราการส่วนตัว', description: 'ใช้ปุ่มฉุกเฉินครบ 300 ครั้ง',
      icon: Icons.admin_panel_settings_rounded),
  BadgeDef(id: 'pn_400', group: BadgeGroup.panic, threshold: 400, bonus: 200,
      title: 'กำแพงใจ', description: 'ใช้ปุ่มฉุกเฉินครบ 400 ครั้ง',
      icon: Icons.policy_rounded),
  BadgeDef(id: 'pn_500', group: BadgeGroup.panic, threshold: 500, bonus: 300,
      title: 'ตำนานแห่งเซฟโซน', description: 'ใช้ปุ่มฉุกเฉินครบ 500 ครั้ง',
      icon: Icons.stars_rounded),
  // โทรปลอม
  BadgeDef(id: 'fc_10', group: BadgeGroup.fakeCall, threshold: 10, bonus: 5,
      title: 'นักแสดงมือใหม่', description: 'กดโทรปลอมครบ 10 ครั้ง',
      icon: Icons.call_rounded),
  BadgeDef(id: 'fc_20', group: BadgeGroup.fakeCall, threshold: 20, bonus: 10,
      title: 'สายหลบลี้', description: 'กดโทรปลอมครบ 20 ครั้ง',
      icon: Icons.phone_in_talk_rounded),
  BadgeDef(id: 'fc_30', group: BadgeGroup.fakeCall, threshold: 30, bonus: 15,
      title: 'โทรเข้าได้จังหวะ', description: 'กดโทรปลอมครบ 30 ครั้ง',
      icon: Icons.ring_volume_rounded),
  BadgeDef(id: 'fc_50', group: BadgeGroup.fakeCall, threshold: 50, bonus: 25,
      title: 'ปรมาจารย์สายด่วน', description: 'กดโทรปลอมครบ 50 ครั้ง',
      icon: Icons.phone_callback_rounded),
  BadgeDef(id: 'fc_100', group: BadgeGroup.fakeCall, threshold: 100, bonus: 50,
      title: 'ร้อยสายช่วยชีวิต', description: 'กดโทรปลอมครบ 100 ครั้ง',
      icon: Icons.support_agent_rounded),
  BadgeDef(id: 'fc_200', group: BadgeGroup.fakeCall, threshold: 200, bonus: 100,
      title: 'ผู้จัดการสายเรียกเข้า', description: 'กดโทรปลอมครบ 200 ครั้ง',
      icon: Icons.headset_mic_rounded),
  BadgeDef(id: 'fc_300', group: BadgeGroup.fakeCall, threshold: 300, bonus: 150,
      title: 'เพื่อนสนิทในโทรศัพท์', description: 'กดโทรปลอมครบ 300 ครั้ง',
      icon: Icons.contact_phone_rounded),
  BadgeDef(id: 'fc_400', group: BadgeGroup.fakeCall, threshold: 400, bonus: 200,
      title: 'นักแสดงรางวัลออสการ์', description: 'กดโทรปลอมครบ 400 ครั้ง',
      icon: Icons.theater_comedy_rounded),
  BadgeDef(id: 'fc_500', group: BadgeGroup.fakeCall, threshold: 500, bonus: 300,
      title: 'ตำนานสายปลอม', description: 'กดโทรปลอมครบ 500 ครั้ง',
      icon: Icons.phone_forwarded_rounded),
  // วันที่พลังงานเหลือเกิน 70% (นับวันที่จบแล้ว ไม่ต้องติดกัน)
  BadgeDef(id: 'en_10', group: BadgeGroup.energy, threshold: 10, bonus: 5,
      title: 'วันสดชื่น', description: 'พลังงานเหลือเกิน 70% ครบ 10 วัน',
      icon: Icons.battery_full_rounded),
  BadgeDef(id: 'en_20', group: BadgeGroup.energy, threshold: 20, bonus: 10,
      title: 'แบตเต็มๆ', description: 'พลังงานเหลือเกิน 70% ครบ 20 วัน',
      icon: Icons.bolt_rounded),
  BadgeDef(id: 'en_30', group: BadgeGroup.energy, threshold: 30, bonus: 15,
      title: 'ชาร์จดี', description: 'พลังงานเหลือเกิน 70% ครบ 30 วัน',
      icon: Icons.battery_charging_full_rounded),
  BadgeDef(id: 'en_50', group: BadgeGroup.energy, threshold: 50, bonus: 25,
      title: 'วันสบายใจ', description: 'พลังงานเหลือเกิน 70% ครบ 50 วัน',
      icon: Icons.wb_sunny_rounded),
  BadgeDef(id: 'en_100', group: BadgeGroup.energy, threshold: 100, bonus: 50,
      title: 'ร้อยวันพลังเหลือเฟือ', description: 'พลังงานเหลือเกิน 70% ครบ 100 วัน',
      icon: Icons.eco_rounded),
  BadgeDef(id: 'en_200', group: BadgeGroup.energy, threshold: 200, bonus: 100,
      title: 'คุมพลังเป็น', description: 'พลังงานเหลือเกิน 70% ครบ 200 วัน',
      icon: Icons.spa_rounded),
  BadgeDef(id: 'en_300', group: BadgeGroup.energy, threshold: 300, bonus: 150,
      title: 'สมดุลเมจิก', description: 'พลังงานเหลือเกิน 70% ครบ 300 วัน',
      icon: Icons.balance_rounded),
  BadgeDef(id: 'en_400', group: BadgeGroup.energy, threshold: 400, bonus: 200,
      title: 'เจ้าแห่งพลังงาน', description: 'พลังงานเหลือเกิน 70% ครบ 400 วัน',
      icon: Icons.flash_on_rounded),
  BadgeDef(id: 'en_500', group: BadgeGroup.energy, threshold: 500, bonus: 300,
      title: 'พลังงานไม่มีตก', description: 'พลังงานเหลือเกิน 70% ครบ 500 วัน',
      icon: Icons.offline_bolt_rounded),
  // บันทึกประจำวัน (นับจำนวนวัน ไม่ต้องติดกัน)
  BadgeDef(id: 'jn_10', group: BadgeGroup.journal, threshold: 10, bonus: 5,
      title: 'เริ่มจดบันทึก', description: 'เขียนบันทึกประจำวันครบ 10 วัน',
      icon: Icons.edit_note_rounded),
  BadgeDef(id: 'jn_20', group: BadgeGroup.journal, threshold: 20, bonus: 10,
      title: 'จดเป็นนิสัย', description: 'เขียนบันทึกประจำวันครบ 20 วัน',
      icon: Icons.menu_book_rounded),
  BadgeDef(id: 'jn_30', group: BadgeGroup.journal, threshold: 30, bonus: 15,
      title: 'ครบเดือนแห่งความคิด', description: 'เขียนบันทึกประจำวันครบ 30 วัน',
      icon: Icons.book_rounded),
  BadgeDef(id: 'jn_50', group: BadgeGroup.journal, threshold: 50, bonus: 25,
      title: 'นักเล่าเรื่องในใจ', description: 'เขียนบันทึกประจำวันครบ 50 วัน',
      icon: Icons.auto_stories_rounded),
  BadgeDef(id: 'jn_100', group: BadgeGroup.journal, threshold: 100, bonus: 50,
      title: 'ร้อยหน้าแห่งตัวตน', description: 'เขียนบันทึกประจำวันครบ 100 วัน',
      icon: Icons.history_edu_rounded),
  BadgeDef(id: 'jn_200', group: BadgeGroup.journal, threshold: 200, bonus: 100,
      title: 'สมุดเล่มหนา', description: 'เขียนบันทึกประจำวันครบ 200 วัน',
      icon: Icons.library_books_rounded),
  BadgeDef(id: 'jn_300', group: BadgeGroup.journal, threshold: 300, bonus: 150,
      title: 'คลังความทรงจำ', description: 'เขียนบันทึกประจำวันครบ 300 วัน',
      icon: Icons.bookmarks_rounded),
  BadgeDef(id: 'jn_400', group: BadgeGroup.journal, threshold: 400, bonus: 200,
      title: 'นักจดบันทึกมืออาชีพ', description: 'เขียนบันทึกประจำวันครบ 400 วัน',
      icon: Icons.draw_rounded),
  BadgeDef(id: 'jn_500', group: BadgeGroup.journal, threshold: 500, bonus: 300,
      title: 'หนังสือชีวิตเล่มโต', description: 'เขียนบันทึกประจำวันครบ 500 วัน',
      icon: Icons.collections_bookmark_rounded),
  // แบบทดสอบ
  BadgeDef(id: 'qz_3', group: BadgeGroup.quiz, threshold: 3, bonus: 5,
      title: 'ลองสำรวจตัวเอง', description: 'ทำแบบทดสอบครบ 3 ครั้ง',
      icon: Icons.quiz_rounded),
  BadgeDef(id: 'qz_6', group: BadgeGroup.quiz, threshold: 6, bonus: 10,
      title: 'เริ่มเข้าใจตัวเอง', description: 'ทำแบบทดสอบครบ 6 ครั้ง',
      icon: Icons.help_center_rounded),
  BadgeDef(id: 'qz_9', group: BadgeGroup.quiz, threshold: 9, bonus: 15,
      title: 'คนช่างสังเกต', description: 'ทำแบบทดสอบครบ 9 ครั้ง',
      icon: Icons.fact_check_rounded),
  BadgeDef(id: 'qz_12', group: BadgeGroup.quiz, threshold: 12, bonus: 25,
      title: 'ติดตามตัวเองต่อเนื่อง', description: 'ทำแบบทดสอบครบ 12 ครั้ง',
      icon: Icons.insights_rounded),
  BadgeDef(id: 'qz_15', group: BadgeGroup.quiz, threshold: 15, bonus: 50,
      title: 'นักสำรวจใจ', description: 'ทำแบบทดสอบครบ 15 ครั้ง',
      icon: Icons.explore_rounded),
  BadgeDef(id: 'qz_20', group: BadgeGroup.quiz, threshold: 20, bonus: 100,
      title: 'เข้าใจตัวเองลึกซึ้ง', description: 'ทำแบบทดสอบครบ 20 ครั้ง',
      icon: Icons.track_changes_rounded),
  BadgeDef(id: 'qz_25', group: BadgeGroup.quiz, threshold: 25, bonus: 150,
      title: 'ผู้รู้จักตัวเองดี', description: 'ทำแบบทดสอบครบ 25 ครั้ง',
      icon: Icons.emoji_objects_rounded),
  BadgeDef(id: 'qz_35', group: BadgeGroup.quiz, threshold: 35, bonus: 200,
      title: 'นักจิตวิทยาประจำตัว', description: 'ทำแบบทดสอบครบ 35 ครั้ง',
      icon: Icons.lightbulb_rounded),
  BadgeDef(id: 'qz_50', group: BadgeGroup.quiz, threshold: 50, bonus: 300,
      title: 'ผู้รู้แจ้งในตนเอง', description: 'ทำแบบทดสอบครบ 50 ครั้ง',
      icon: Icons.travel_explore_rounded),
  // อ่านบทความไม่ซ้ำกัน
  BadgeDef(id: 'ar_10', group: BadgeGroup.article, threshold: 10, bonus: 5,
      title: 'นักอ่านหน้าใหม่', description: 'อ่านบทความไม่ซ้ำกันครบ 10 บทความ',
      icon: Icons.article_rounded),
  BadgeDef(id: 'ar_20', group: BadgeGroup.article, threshold: 20, bonus: 10,
      title: 'หนอนหนังสือ', description: 'อ่านบทความไม่ซ้ำกันครบ 20 บทความ',
      icon: Icons.chrome_reader_mode_rounded),
  BadgeDef(id: 'ar_30', group: BadgeGroup.article, threshold: 30, bonus: 15,
      title: 'อ่านไม่หยุด', description: 'อ่านบทความไม่ซ้ำกันครบ 30 บทความ',
      icon: Icons.import_contacts_rounded),
  BadgeDef(id: 'ar_50', group: BadgeGroup.article, threshold: 50, bonus: 25,
      title: 'ชอบเรียนรู้', description: 'อ่านบทความไม่ซ้ำกันครบ 50 บทความ',
      icon: Icons.school_rounded),
  BadgeDef(id: 'ar_100', group: BadgeGroup.article, threshold: 100, bonus: 50,
      title: 'ร้อยบทความ', description: 'อ่านบทความไม่ซ้ำกันครบ 100 บทความ',
      icon: Icons.local_library_rounded),
  BadgeDef(id: 'ar_200', group: BadgeGroup.article, threshold: 200, bonus: 100,
      title: 'นักอ่านตัวยง', description: 'อ่านบทความไม่ซ้ำกันครบ 200 บทความ',
      icon: Icons.newspaper_rounded),
  BadgeDef(id: 'ar_300', group: BadgeGroup.article, threshold: 300, bonus: 150,
      title: 'ปราชญ์แห่งบทความ', description: 'อ่านบทความไม่ซ้ำกันครบ 300 บทความ',
      icon: Icons.bookmark_added_rounded),
  BadgeDef(id: 'ar_400', group: BadgeGroup.article, threshold: 400, bonus: 200,
      title: 'บรรณารักษ์ประจำใจ', description: 'อ่านบทความไม่ซ้ำกันครบ 400 บทความ',
      icon: Icons.pageview_rounded),
  BadgeDef(id: 'ar_500', group: BadgeGroup.article, threshold: 500, bonus: 300,
      title: 'ห้องสมุดเดินได้', description: 'อ่านบทความไม่ซ้ำกันครบ 500 บทความ',
      icon: Icons.read_more_rounded),
];

class BadgeStats {
  const BadgeStats({
    required this.bestStreak,
    required this.bestIntrovertPercent,
    required this.panicTotal,
    required this.fakeCallTotal,
    required this.goodEnergyDays,
    required this.journalDays,
    required this.quizCount,
    required this.articlesRead,
  });
  final int bestStreak;
  final int bestIntrovertPercent;
  final int panicTotal;
  final int fakeCallTotal;
  final int goodEnergyDays;
  final int journalDays;
  final int quizCount;
  final int articlesRead;

  int valueFor(BadgeGroup g) {
    switch (g) {
      case BadgeGroup.checkIn:
        return bestStreak;
      case BadgeGroup.introvert:
        return bestIntrovertPercent;
      case BadgeGroup.panic:
        return panicTotal;
      case BadgeGroup.fakeCall:
        return fakeCallTotal;
      case BadgeGroup.energy:
        return goodEnergyDays;
      case BadgeGroup.journal:
        return journalDays;
      case BadgeGroup.quiz:
        return quizCount;
      case BadgeGroup.article:
        return articlesRead;
    }
  }
}

class BadgeService {
  BadgeService._();
  static final BadgeService instance = BadgeService._();

  static const _kUnlocked = 'badges_unlocked'; // id -> yyyy-MM-dd
  static const _kBestIntrovert = 'badges_best_introvert';
  static const _kBestJournal = 'badges_best_journal';

  bool _running = false;

  Future<Map<String, String>> getUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    return _readUnlocked(prefs);
  }

  Map<String, String> _readUnlocked(SharedPreferences prefs) {
    final raw = prefs.getString(_kUnlocked);
    if (raw == null || raw.isEmpty) return {};
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return m.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      return {};
    }
  }

  Future<BadgeStats> getStats() async {
    final prefs = await SharedPreferences.getInstance();
    final check = await CheckInService.instance.getState();
    final quiz = await PersonalityQuizService.instance.getResult();
    final panic = await PanicStatsService.instance.getStats();

    var bestIntro = prefs.getInt(_kBestIntrovert) ?? 0;
    if (quiz != null && quiz.percent > bestIntro) {
      bestIntro = quiz.percent;
      await prefs.setInt(_kBestIntrovert, bestIntro);
    }
    // จำนวนวันที่เขียนบันทึก: เก็บค่าสูงสุดไว้ เผื่อผู้ใช้ลบบันทึกทีหลัง Badge จะได้ไม่หาย
    final journal = await JournalService.instance.getStats();
    var bestJournal = prefs.getInt(_kBestJournal) ?? 0;
    if (journal.totalEntries > bestJournal) {
      bestJournal = journal.totalEntries;
      await prefs.setInt(_kBestJournal, bestJournal);
    }
    return BadgeStats(
      bestStreak: check.longestStreak,
      bestIntrovertPercent: bestIntro,
      panicTotal: panic.total,
      fakeCallTotal: await FakeCallStatsService.instance.getTotal(),
      goodEnergyDays: await SocialEnergyService.instance.getGoodDaysCount(),
      journalDays: bestJournal,
      quizCount: await PersonalityQuizService.instance.getTakenCount(),
      articlesRead: await ArticleReadService.instance.getCount(),
    );
  }

  /// ตรวจว่ามี Badge ใหม่ที่ปลดล็อกได้ไหม แล้วบันทึก + แจกคะแนนโบนัส (+ แจ้งเตือนถ้า [notify])
  /// คืนรายการ Badge ที่เพิ่งได้
  Future<List<BadgeDef>> evaluate({bool notify = true}) async {
    if (_running) return const [];
    _running = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final stats = await getStats();
      final unlocked = _readUnlocked(prefs);
      final fresh = <BadgeDef>[];
      final n = DateTime.now();
      final today = CheckInService.keyFor(n);

      for (final b in kBadges) {
        if (unlocked.containsKey(b.id)) continue;
        if (stats.valueFor(b.group) >= b.threshold) {
          unlocked[b.id] = today;
          fresh.add(b);
        }
      }
      if (fresh.isEmpty) return const [];

      await prefs.setString(_kUnlocked, jsonEncode(unlocked));
      final bonus = fresh.fold<int>(0, (a, b) => a + b.bonus);
      await CheckInService.instance.addPoints(bonus);

      if (notify) {
        final names = fresh.map((b) => '"${b.title}"').join(', ');
        appMessengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            duration: const Duration(seconds: 5),
            content: Text('ได้ Badge ใหม่: $names  +$bonus คะแนน'),
          ));
      }
      return fresh;
    } finally {
      _running = false;
    }
  }
}
