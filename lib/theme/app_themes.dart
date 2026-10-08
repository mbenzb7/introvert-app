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

  static final List<AppThemeDef> all = [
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
      name: 'โรส ควอตซ์',
      description: 'ชมพูกุหลาบนุ่มๆ ธีมตั้งต้น',
      cost: 0,
      light: AppPalette.lightBase,
      dark: AppPalette.darkBase,
    ),
    AppThemeDef(
      id: 'sage',
      name: 'เอเมอรัลด์ มิสต์',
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
      name: 'ซาฟไฟร์ เบย์',
      description: 'ฟ้าไพลินเย็นๆ ให้ใจนิ่ง',
      cost: 25,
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
      cost: 25,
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
      cost: 25,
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
      cost: 50,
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
      id: 'ironman',
      name: 'รูบี้ โกลด์',
      description: 'แดงทับทิมกับทองเมทัลลิกบนพื้นเทาเหล็ก',
      cost: 50,
      light: AppPalette.lightBase.copyWith(
        paper: const Color(0xFFEBECEE),
        paperSoft: const Color(0xFFDCDEE2),
        canvas: const Color(0xFFC7CAD0),
        inkDeep: const Color(0xFF2A1114),
        inkDeep2: const Color(0xFF45191E),
        berry: const Color(0xFFC4252B),
        berrySoft: const Color(0xFFF3D2D3),
        gold: const Color(0xFFC79A1B),
        goldSoft: const Color(0xFFF1E0A5),
      ),
      dark: AppPalette.darkBase.copyWith(
        paper: const Color(0xFF16181C),
        paperSoft: const Color(0xFF22252B),
        canvas: const Color(0xFF0E1013),
        inkDeep: const Color(0xFF3A1519),
        inkDeep2: const Color(0xFF52201F),
        berry: const Color(0xFFE0393F),
        berrySoft: const Color(0xFF4D2023),
        gold: const Color(0xFFE3B735),
        goldSoft: const Color(0xFF4A3F1B),
      ),
    ),
    AppThemeDef(
      id: 'captain',
      name: 'สตาร์ไลท์ เซนทิเนล',
      description: 'น้ำเงินกรมท่ากับแดงเข้ม และฟ้าเหล็กเหมือนแสงดาว',
      cost: 50,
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
      id: 'redtide',
      name: 'คริมสัน เอ็มเบอร์',
      description: 'แดงสดกับดำและเหลืองประกายไฟ',
      cost: 50,
      light: AppPalette.lightBase.copyWith(
        paper: const Color(0xFFF4EFEE),
        paperSoft: const Color(0xFFE9E1DF),
        canvas: const Color(0xFFD9CECB),
        inkDeep: const Color(0xFF1C1C1C),
        inkDeep2: const Color(0xFF333333),
        berry: const Color(0xFFD01F1A),
        berrySoft: const Color(0xFFF5D3D1),
        gold: const Color(0xFFC9A400),
        goldSoft: const Color(0xFFF5E8A0),
      ),
      dark: AppPalette.darkBase.copyWith(
        paper: const Color(0xFF151314),
        paperSoft: const Color(0xFF221E1F),
        canvas: const Color(0xFF0D0B0C),
        inkDeep: const Color(0xFF2C2728),
        inkDeep2: const Color(0xFF403A3B),
        berry: const Color(0xFFE5413B),
        berrySoft: const Color(0xFF4E2321),
        gold: const Color(0xFFF0CC1A),
        goldSoft: const Color(0xFF4A421A),
      ),
    ),
    AppThemeDef(
      id: 'goldblue',
      name: 'รอยัล ซันไรส์',
      description: 'น้ำเงินรอยัลกับเหลืองทองสดใสเหมือนรุ่งอรุณ',
      cost: 50,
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
  ];

  static bool exists(String id) => all.any((t) => t.id == id);

  static AppThemeDef byId(String id) =>
      all.firstWhere((t) => t.id == id, orElse: () => all.first);
}
