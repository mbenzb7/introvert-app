import 'package:flutter/material.dart';
import 'app_palette.dart';

/// ธีมสี 1 ชุด — แต่ละธีมเปลี่ยนโทนหลัก (accent) และโทนพื้นหลัง ทั้งโหมดสว่างและมืด
class AppThemeDef {
  const AppThemeDef({
    required this.id,
    required this.name,
    required this.description,
    required this.cost,
    required this.light,
    required this.dark,
  });

  final String id;
  final String name;
  final String description;

  /// 0 = ใช้ได้เลย, มากกว่า 0 = ต้องแลกด้วยคะแนนเช็คอิน
  final int cost;
  final AppPalette light;
  final AppPalette dark;

  AppPalette paletteFor(Brightness b) =>
      b == Brightness.dark ? dark.withDarkSurfaces() : light;
}

class AppThemes {
  AppThemes._();

  static const defaultId = 'berry';

  static final List<AppThemeDef> _base = [
    const AppThemeDef(
      id: 'superdark',
      name: 'โมโน นัวร์',
      description: 'ขาว เทา ดำล้วน ไม่มีสีอื่นปน เรียบและนิ่งที่สุด',
      cost: 0,
      light: AppPalette(
        canvas: Color(0xFFD4D4D4),
        paper: Color(0xFFF2F2F2),
        paperSoft: Color(0xFFE3E3E3),
        card: Color(0xFFFFFFFF),
        onAccent: Color(0xFFFFFFFF),
        inkDeep: Color(0xFF1A1A1A),
        inkDeep2: Color(0xFF303030),
        slate: Color(0xFF777777),
        slateSoft: Color(0xFFBBBBBB),
        berry: Color(0xFF333333),
        berrySoft: Color(0xFFDADADA),
        gold: Color(0xFF555555),
        goldSoft: Color(0xFFD9D9D9),
        textStrong: Color(0xFF111111),
        textMuted: Color(0xFF666666),
        textOnDark: Color(0xFFF2F2F2),
        textOnDarkMuted: Color(0xFFB5B5B5),
      ),
      dark: AppPalette(
        canvas: Color(0xFF000000),
        paper: Color(0xFF0A0A0A),
        paperSoft: Color(0xFF2B2B2B),
        card: Color(0xFF161616),
        onAccent: Color(0xFFFFFFFF),
        inkDeep: Color(0xFF1E1E1E),
        inkDeep2: Color(0xFF2C2C2C),
        slate: Color(0xFF9A9A9A),
        slateSoft: Color(0xFF555555),
        berry: Color(0xFF7A7A7A),
        berrySoft: Color(0xFF2A2A2A),
        gold: Color(0xFFD0D0D0),
        goldSoft: Color(0xFF3A3A3A),
        textStrong: Color(0xFFEDEDED),
        textMuted: Color(0xFFA0A0A0),
        textOnDark: Color(0xFFF2F2F2),
        textOnDarkMuted: Color(0xFFB5B5B5),
      ),
    ),
    AppThemeDef(
      id: 'berry',
      name: 'ดารา ดัสก์',
      description: 'ชมพูกุหลาบนุ่มๆ ธีมตั้งต้น',
      cost: 0,
      light: AppPalette.lightBase,
      dark: AppPalette.darkBase,
    ),
    AppThemeDef(
      id: 'sage',
      name: 'ลูน่า มิสต์',
      description: 'เขียวมรกตสงบๆ เหมือนนั่งในสวน',
      cost: 0,
      light: AppPalette.lightBase.copyWith(
        paper: const Color(0xFFEDEFE7),
        paperSoft: const Color(0xFFE0E4D8),
        canvas: const Color(0xFFD3D8C9),
        inkDeep: const Color(0xFF26352E),
        inkDeep2: const Color(0xFF334A3F),
        berry: const Color(0xFF4F7A62),
        berrySoft: const Color(0xFFD2E3D8),
      ),
      dark: AppPalette.darkBase.copyWith(
        paper: const Color(0xFF141B17),
        paperSoft: const Color(0xFF1F2A24),
        canvas: const Color(0xFF0E1411),
        inkDeep: const Color(0xFF263A31),
        inkDeep2: const Color(0xFF32503F),
        berry: const Color(0xFF6FA386),
        berrySoft: const Color(0xFF2B3F33),
      ),
    ),
    AppThemeDef(
      id: 'ocean',
      name: 'ออร์บิท ลากูน',
      description: 'ฟ้าไพลินเย็นๆ ให้ใจนิ่ง',
      cost: 150,
      light: AppPalette.lightBase.copyWith(
        paper: const Color(0xFFE9EEF1),
        paperSoft: const Color(0xFFDAE3E8),
        canvas: const Color(0xFFC9D5DC),
        inkDeep: const Color(0xFF1F3347),
        inkDeep2: const Color(0xFF2B4863),
        berry: const Color(0xFF3F7CA6),
        berrySoft: const Color(0xFFCCE0EE),
      ),
      dark: AppPalette.darkBase.copyWith(
        paper: const Color(0xFF11181E),
        paperSoft: const Color(0xFF1B2630),
        canvas: const Color(0xFF0B1116),
        inkDeep: const Color(0xFF1F3347),
        inkDeep2: const Color(0xFF2B4863),
        berry: const Color(0xFF5A9CC6),
        berrySoft: const Color(0xFF23384A),
      ),
    ),
    AppThemeDef(
      id: 'lavender',
      name: 'ไลแลค ดรีม',
      description: 'ม่วงอเมทิสต์ละมุนๆ',
      cost: 150,
      light: AppPalette.lightBase.copyWith(
        paper: const Color(0xFFEEECF3),
        paperSoft: const Color(0xFFE2DEEC),
        canvas: const Color(0xFFD5D0E3),
        inkDeep: const Color(0xFF2E2A45),
        inkDeep2: const Color(0xFF3F3A62),
        berry: const Color(0xFF7B63B0),
        berrySoft: const Color(0xFFDCD3EE),
      ),
      dark: AppPalette.darkBase.copyWith(
        paper: const Color(0xFF16141F),
        paperSoft: const Color(0xFF221F30),
        canvas: const Color(0xFF100E17),
        inkDeep: const Color(0xFF332E52),
        inkDeep2: const Color(0xFF433D6B),
        berry: const Color(0xFF9B85CE),
        berrySoft: const Color(0xFF362F4F),
      ),
    ),
    AppThemeDef(
      id: 'peach',
      name: 'เมโลว์ ซันเซ็ต',
      description: 'ส้มอำพันอบอุ่นยามเย็น',
      cost: 150,
      light: AppPalette.lightBase.copyWith(
        paper: const Color(0xFFF3ECE5),
        paperSoft: const Color(0xFFEADFD3),
        canvas: const Color(0xFFDFD0BF),
        inkDeep: const Color(0xFF3A2B2A),
        inkDeep2: const Color(0xFF523C38),
        berry: const Color(0xFFC0623C),
        berrySoft: const Color(0xFFF2D7C7),
      ),
      dark: AppPalette.darkBase.copyWith(
        paper: const Color(0xFF1C1715),
        paperSoft: const Color(0xFF2A221F),
        canvas: const Color(0xFF130F0E),
        inkDeep: const Color(0xFF3E2D2A),
        inkDeep2: const Color(0xFF543D38),
        berry: const Color(0xFFD97E57),
        berrySoft: const Color(0xFF4A2E22),
      ),
    ),
    AppThemeDef(
      id: 'magic',
      name: 'มิดไนท์ เมจิก',
      description: 'แดงเลือดหมูกับทองบนกระดาษเก่า ให้ฟีลห้องสมุดเวทมนตร์ยามค่ำ',
      cost: 300,
      light: AppPalette.lightBase.copyWith(
        paper: const Color(0xFFF2EAD6),
        paperSoft: const Color(0xFFE7DCC0),
        canvas: const Color(0xFFD8CBA8),
        inkDeep: const Color(0xFF2B1418),
        inkDeep2: const Color(0xFF42202A),
        berry: const Color(0xFF8A1F2E),
        berrySoft: const Color(0xFFEBCFD1),
        gold: const Color(0xFFB08A1E),
        goldSoft: const Color(0xFFEEDDA6),
      ),
      dark: AppPalette.darkBase.copyWith(
        paper: const Color(0xFF1B1411),
        paperSoft: const Color(0xFF2A201B),
        canvas: const Color(0xFF120D0B),
        inkDeep: const Color(0xFF3A1A20),
        inkDeep2: const Color(0xFF52262F),
        berry: const Color(0xFFC24557),
        berrySoft: const Color(0xFF4D2229),
        gold: const Color(0xFFDDB63F),
        goldSoft: const Color(0xFF4A3D1C),
      ),
    ),
    AppThemeDef(
      id: 'captain',
      name: 'สตาร์ไลท์ เซนทิเนล',
      description: 'น้ำเงินกรมท่ากับแดงเข้ม และฟ้าเหล็กเหมือนแสงดาว',
      cost: 300,
      light: AppPalette.lightBase.copyWith(
        paper: const Color(0xFFEBEEF4),
        paperSoft: const Color(0xFFDCE1EC),
        canvas: const Color(0xFFC7CFDF),
        inkDeep: const Color(0xFF14264A),
        inkDeep2: const Color(0xFF1F3868),
        berry: const Color(0xFFB3202F),
        berrySoft: const Color(0xFFF0D0D4),
        gold: const Color(0xFF3E6FB0),
        goldSoft: const Color(0xFFCFDCF0),
      ),
      dark: AppPalette.darkBase.copyWith(
        paper: const Color(0xFF10151F),
        paperSoft: const Color(0xFF1B2230),
        canvas: const Color(0xFF0A0E15),
        inkDeep: const Color(0xFF1B3260),
        inkDeep2: const Color(0xFF284480),
        berry: const Color(0xFFD0434F),
        berrySoft: const Color(0xFF4A2229),
        gold: const Color(0xFF6A9AE0),
        goldSoft: const Color(0xFF22344F),
      ),
    ),
    AppThemeDef(
      id: 'goldblue',
      name: 'รอยัล ซันไรส์',
      description: 'น้ำเงินรอยัลกับเหลืองทองสดใสเหมือนรุ่งอรุณ',
      cost: 150,
      light: AppPalette.lightBase.copyWith(
        paper: const Color(0xFFF1F1EA),
        paperSoft: const Color(0xFFE4E5DA),
        canvas: const Color(0xFFD2D4C4),
        inkDeep: const Color(0xFF102A63),
        inkDeep2: const Color(0xFF1A3C85),
        berry: const Color(0xFF1D428A),
        berrySoft: const Color(0xFFCFD9EE),
        gold: const Color(0xFFD9A200),
        goldSoft: const Color(0xFFFBE7A0),
      ),
      dark: AppPalette.darkBase.copyWith(
        paper: const Color(0xFF0F1523),
        paperSoft: const Color(0xFF1A2236),
        canvas: const Color(0xFF090D17),
        inkDeep: const Color(0xFF173477),
        inkDeep2: const Color(0xFF214598),
        berry: const Color(0xFF4F7FD6),
        berrySoft: const Color(0xFF1F3257),
        gold: const Color(0xFFFFC72C),
        goldSoft: const Color(0xFF4A3D14),
      ),
    ),
    AppThemeDef(
      id: 'aurora',
      name: 'ออโรร่า ทไวไลท์',
      description: 'เขียวน้ำทะเลเรืองแสงกับม่วงอเมทิสต์บนฟ้ายามค่ำ เหมือนแสงเหนือ',
      cost: 300,
      light: AppPalette.lightBase.copyWith(
        paper: const Color(0xFFEAF3F2),
        paperSoft: const Color(0xFFD9E8E7),
        canvas: const Color(0xFFC3D7D6),
        inkDeep: const Color(0xFF0B2B3A),
        inkDeep2: const Color(0xFF124559),
        berry: const Color(0xFF0E8C86),
        berrySoft: const Color(0xFFC8E8E4),
        gold: const Color(0xFF7A5CC8),
        goldSoft: const Color(0xFFDDD3F3),
      ),
      dark: AppPalette.darkBase.copyWith(
        paper: const Color(0xFF0B1418),
        paperSoft: const Color(0xFF16252B),
        canvas: const Color(0xFF070D10),
        inkDeep: const Color(0xFF0E3B4A),
        inkDeep2: const Color(0xFF15546A),
        berry: const Color(0xFF2FD1C2),
        berrySoft: const Color(0xFF123A3A),
        gold: const Color(0xFFA68BFF),
        goldSoft: const Color(0xFF2D2748),
      ),
    ),
    AppThemeDef(
      id: 'jade',
      name: 'เจด คอปเปอร์',
      description: 'เขียวหยกลึกกับทองแดงอุ่นๆ บนพื้นงาช้าง ดูหรูและสงบ',
      cost: 300,
      light: AppPalette.lightBase.copyWith(
        paper: const Color(0xFFF4F1E8),
        paperSoft: const Color(0xFFE9E4D4),
        canvas: const Color(0xFFD8D1BC),
        inkDeep: const Color(0xFF0F2E26),
        inkDeep2: const Color(0xFF184236),
        berry: const Color(0xFF1E7A5C),
        berrySoft: const Color(0xFFCDE6DC),
        gold: const Color(0xFFB4693A),
        goldSoft: const Color(0xFFF0D3BE),
      ),
      dark: AppPalette.darkBase.copyWith(
        paper: const Color(0xFF0C1613),
        paperSoft: const Color(0xFF182622),
        canvas: const Color(0xFF070E0C),
        inkDeep: const Color(0xFF123D31),
        inkDeep2: const Color(0xFF1B5645),
        berry: const Color(0xFF3DBE92),
        berrySoft: const Color(0xFF1B3A31),
        gold: const Color(0xFFE08A52),
        goldSoft: const Color(0xFF4A2F1E),
      ),
    ),
  ];

  // ---------------- ธีมโทนสีล้วน ----------------
  // ทุกสีในธีมมาจากเฉดเดียว (hue เดียว) ไล่จากอ่อนไปเข้ม ทั้งโหมดสว่างและมืด

  static double _c(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

  static Color _hsl(double hue, double sat, double l) =>
      HSLColor.fromAHSL(1, hue, _c(sat), _c(l)).toColor();

  static Color _onFor(Color accent) =>
      accent.computeLuminance() > 0.45 ? const Color(0xFF1A1A1A) : Colors.white;

  static AppThemeDef _mono({
    required String id,
    required String name,
    required String description,
    required double hue,
    required double sat,
    int cost = 75,
    double accentL = 0.42,
    double darkAccentL = 0.62,
    double lightPaperL = 0.94,
    double lightInkL = 0.17,
    double darkPaperL = 0.08,
  }) {
    Color l(double s, double light) => _hsl(hue, s, light);

    final accent = l(sat, accentL);
    final secondary = l(sat, accentL + 0.12);
    final light = AppPalette(
      canvas: l(sat * 0.45, lightPaperL - 0.11),
      paper: l(sat * 0.55, lightPaperL),
      paperSoft: l(sat * 0.50, lightPaperL - 0.05),
      card: l(sat * 0.40, 0.985),
      onAccent: _onFor(accent),
      inkDeep: l(sat * 0.60, lightInkL),
      inkDeep2: l(sat * 0.55, lightInkL + 0.09),
      slate: l(sat * 0.30, 0.46),
      slateSoft: l(sat * 0.35, 0.72),
      berry: accent,
      berrySoft: l(sat, 0.86),
      gold: secondary,
      goldSoft: l(sat, 0.80),
      textStrong: l(sat * 0.40, 0.12),
      textMuted: l(sat * 0.20, 0.40),
      textOnDark: l(sat * 0.30, 0.95),
      textOnDarkMuted: l(sat * 0.20, 0.75),
    );

    final darkAccent = l(sat, darkAccentL);
    final dark = AppPalette(
      canvas: l(sat * 0.50, darkPaperL - 0.03),
      paper: l(sat * 0.50, darkPaperL),
      paperSoft: l(sat * 0.45, darkPaperL + 0.06),
      card: l(sat * 0.45, darkPaperL + 0.04),
      onAccent: _onFor(darkAccent),
      inkDeep: l(sat * 0.60, 0.20),
      inkDeep2: l(sat * 0.55, 0.28),
      slate: l(sat * 0.30, 0.66),
      slateSoft: l(sat * 0.30, 0.28),
      berry: darkAccent,
      berrySoft: l(sat * 0.70, 0.22),
      gold: l(sat, darkAccentL + 0.12),
      goldSoft: l(sat * 0.70, 0.25),
      textStrong: l(sat * 0.30, 0.92),
      textMuted: l(sat * 0.15, 0.66),
      textOnDark: l(sat * 0.30, 0.95),
      textOnDarkMuted: l(sat * 0.20, 0.75),
    );

    return AppThemeDef(
      id: id,
      name: name,
      description: description,
      cost: cost,
      light: light,
      dark: dark,
    );
  }

  static final List<AppThemeDef> monoThemes = [
    _mono(
      id: 'mono_purple',
      name: 'อเมทิสต์ เวลเวท',
      description: 'ม่วงอ่อนไปจนเข้ม',
      hue: 272,
      sat: 0.45,
      accentL: 0.46,
    ),
    _mono(
      id: 'mono_blue',
      name: 'ซาฟไฟร์ สกาย',
      description: 'น้ำเงินอ่อนไปจนเข้ม',
      hue: 216,
      sat: 0.55,
    ),
    _mono(
      id: 'mono_green',
      name: 'เอเมอรัลด์ ไอวี่',
      description: 'เขียวอ่อนไปจนเข้ม',
      hue: 140,
      sat: 0.38,
      accentL: 0.34,
    ),
    _mono(
      id: 'mono_yellow',
      name: 'ซิทริน ซันไลท์',
      description: 'เหลืองอ่อนไปจนเข้ม',
      hue: 48,
      sat: 0.85,
      accentL: 0.36,
      darkAccentL: 0.60,
    ),
    _mono(
      id: 'mono_orange',
      name: 'อำพัน ฮันนี่',
      description: 'ส้มอ่อนไปจนเข้ม',
      hue: 24,
      sat: 0.80,
      accentL: 0.42,
      darkAccentL: 0.58,
    ),
    _mono(
      id: 'mono_red',
      name: 'การ์เน็ต ไวน์',
      description: 'แดงอ่อนไปจนเข้ม',
      hue: 356,
      sat: 0.62,
      accentL: 0.44,
    ),
    _mono(
      id: 'mono_pink',
      name: 'โรส ควอตซ์',
      description: 'ชมพูอ่อนไปจนเข้ม',
      hue: 334,
      sat: 0.60,
      accentL: 0.46,
      darkAccentL: 0.68,
    ),
    _mono(
      id: 'mono_brown',
      name: 'ไทเกอร์อาย โกโก้',
      description: 'น้ำตาลอ่อนไปจนเข้ม',
      hue: 26,
      sat: 0.38,
      accentL: 0.34,
      darkAccentL: 0.58,
    ),
  ];

  /// เรียงตามราคาน้อยไปมาก (ราคาเท่ากันคงลำดับตามที่ประกาศไว้)
  static final List<AppThemeDef> all = () {
    final list = [..._base, ...monoThemes];
    final order = {for (var i = 0; i < list.length; i++) list[i].id: i};
    list.sort((a, b) {
      final byCost = a.cost.compareTo(b.cost);
      return byCost != 0 ? byCost : order[a.id]!.compareTo(order[b.id]!);
    });
    return list;
  }();

  static bool exists(String id) => all.any((t) => t.id == id);

  static AppThemeDef byId(String id) =>
      all.firstWhere((t) => t.id == id, orElse: () => all.first);
}
