import 'package:flutter/material.dart';

/// ชุดสีครบ 1 ชุด (สำหรับ 1 ธีม × 1 โหมดสว่าง/มืด)
class AppPalette {
  const AppPalette({
    required this.canvas,
    required this.paper,
    required this.paperSoft,
    required this.card,
    required this.onAccent,
    required this.inkDeep,
    required this.inkDeep2,
    required this.slate,
    required this.slateSoft,
    required this.berry,
    required this.berrySoft,
    required this.gold,
    required this.goldSoft,
    required this.textStrong,
    required this.textMuted,
    required this.textOnDark,
    required this.textOnDarkMuted,
  });

  final Color canvas, paper, paperSoft, card, onAccent;
  final Color inkDeep, inkDeep2, slate, slateSoft;
  final Color berry, berrySoft, gold, goldSoft;
  final Color textStrong, textMuted, textOnDark, textOnDarkMuted;

  AppPalette copyWith({
    Color? paper,
    Color? paperSoft,
    Color? canvas,
    Color? inkDeep,
    Color? inkDeep2,
    Color? berry,
    Color? berrySoft,
    Color? gold,
    Color? goldSoft,
    Color? card,
    Color? slateSoft,
  }) =>
      AppPalette(
        canvas: canvas ?? this.canvas,
        paper: paper ?? this.paper,
        paperSoft: paperSoft ?? this.paperSoft,
        card: card ?? this.card,
        onAccent: onAccent,
        inkDeep: inkDeep ?? this.inkDeep,
        inkDeep2: inkDeep2 ?? this.inkDeep2,
        slate: slate,
        slateSoft: slateSoft ?? this.slateSoft,
        berry: berry ?? this.berry,
        berrySoft: berrySoft ?? this.berrySoft,
        gold: gold ?? this.gold,
        goldSoft: goldSoft ?? this.goldSoft,
        textStrong: textStrong,
        textMuted: textMuted,
        textOnDark: textOnDark,
        textOnDarkMuted: textOnDarkMuted,
      );

  /// โหมดมืด: คำนวณพื้นผิวจากสีพื้นหลังของแต่ละธีม ให้การ์ด/ปุ่มที่ปิดอยู่/แถบนำทาง
  /// สว่างกว่าพื้นหลังชัดเจน (ไม่กลืน) และไอคอนที่ไม่ได้เลือกอ่านออก
  AppPalette withDarkSurfaces() => copyWith(
        card: Color.lerp(paper, Colors.white, 0.09),
        paperSoft: Color.lerp(paper, Colors.white, 0.19),
        slateSoft: Color.lerp(slate, paper, 0.30),
      );

  static const lightBase = AppPalette(
    canvas: Color(0xFFDAD5C9),
    paper: Color(0xFFEFEDE7),
    paperSoft: Color(0xFFE4E1D8),
    card: Color(0xFFFFFFFF),
    onAccent: Color(0xFFFFFFFF),
    inkDeep: Color(0xFF262B3A),
    inkDeep2: Color(0xFF323851),
    slate: Color(0xFF6B7A8F),
    slateSoft: Color(0xFFAEB9C4),
    berry: Color(0xFF9C4F63),
    berrySoft: Color(0xFFE7CDD3),
    gold: Color(0xFFB98F2E),
    goldSoft: Color(0xFFEBD9AC),
    textStrong: Color(0xFF232620),
    textMuted: Color(0xFF6F6C63),
    textOnDark: Color(0xFFF1EDE3),
    textOnDarkMuted: Color(0xFFB9BECB),
  );

  static const darkBase = AppPalette(
    canvas: Color(0xFF101218),
    paper: Color(0xFF171A22),
    paperSoft: Color(0xFF222633),
    card: Color(0xFF1F2330),
    onAccent: Color(0xFFFFFFFF),
    inkDeep: Color(0xFF2B3144),
    inkDeep2: Color(0xFF383F58),
    slate: Color(0xFF9AA8BC),
    slateSoft: Color(0xFF3A4350),
    berry: Color(0xFFB5627A),
    berrySoft: Color(0xFF4A2F38),
    gold: Color(0xFFD9B04A),
    goldSoft: Color(0xFF4A3F22),
    textStrong: Color(0xFFECE8DE),
    textMuted: Color(0xFFA9A69C),
    textOnDark: Color(0xFFF1EDE3),
    textOnDarkMuted: Color(0xFFB9BECB),
  );
}
