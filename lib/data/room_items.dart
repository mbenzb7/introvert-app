import 'package:flutter/material.dart';

/// ช่อง (slot) ที่แต่งได้ในห้องและตัวละคร
enum RoomSlot {
  body,
  skin,
  hairStyle,
  hairColor,
  shirt,
  accessory,
  wall,
  floor,
  rug,
  seat,
  desk,
  plant,
  wallArt,
  pet,
}

extension RoomSlotX on RoomSlot {
  String get label {
    switch (this) {
      case RoomSlot.body:
        return 'เพศ';
      case RoomSlot.skin:
        return 'สีผิว';
      case RoomSlot.hairStyle:
        return 'ทรงผม';
      case RoomSlot.hairColor:
        return 'สีผม';
      case RoomSlot.wall:
        return 'ผนัง';
      case RoomSlot.floor:
        return 'พื้น';
      case RoomSlot.rug:
        return 'พรม';
      case RoomSlot.seat:
        return 'ที่นั่ง/นอน';
      case RoomSlot.desk:
        return 'มุมกิจกรรม';
      case RoomSlot.plant:
        return 'ต้นไม้';
      case RoomSlot.wallArt:
        return 'ของแขวนผนัง';
      case RoomSlot.pet:
        return 'สัตว์เลี้ยง';
      case RoomSlot.shirt:
        return 'ชุด';
      case RoomSlot.accessory:
        return 'ของสวมใส่';
    }
  }

  String get noneId => '${name}_none';
}

/// ไอเทม 1 ชิ้น: ถ้ามี [icon] จะวาดเป็นไอคอน, ถ้ามีแต่ [color] จะเป็นแผ่นสี (ผนัง/พื้น/พรม/เสื้อ)
class RoomItem {
  const RoomItem({
    required this.id,
    required this.slot,
    required this.name,
    required this.cost,
    this.icon,
    this.color,
    this.color2,
    this.style,
  });

  final String id;
  final RoomSlot slot;
  final String name;
  final int cost;
  final IconData? icon;
  final Color? color;

  /// สีรอง (เช่น สีเน็คไท/สีลาย/สีเสื้อด้านใน) ของชุด
  final Color? color2;

  /// ลักษณะของชุด: tee, hoodie, dress, suit, stripe, overalls | ทรงผม: short, long, bob, bun, messy | เพศ: male, female, neutral
  final String? style;

  bool get isNone => id == slot.noneId;
}

class RoomItems {
  RoomItems._();

  static RoomItem _none(RoomSlot s) =>
      RoomItem(id: s.noneId, slot: s, name: 'ไม่ใช้', cost: 0);

  static final List<RoomItem> all = [
    // ผนัง
    const RoomItem(id: 'wall_cream', slot: RoomSlot.wall, name: 'ครีมนุ่ม', cost: 0, color: Color(0xFFEDE4D3)),
    const RoomItem(id: 'wall_pink', slot: RoomSlot.wall, name: 'ชมพูพาสเทล', cost: 25, color: Color(0xFFF2D7DD)),
    const RoomItem(id: 'wall_mint', slot: RoomSlot.wall, name: 'เขียวมินต์', cost: 25, color: Color(0xFFD5E6DC)),
    const RoomItem(id: 'wall_sky', slot: RoomSlot.wall, name: 'ฟ้าอ่อน', cost: 25, color: Color(0xFFD3E0EC)),
    const RoomItem(id: 'wall_lilac', slot: RoomSlot.wall, name: 'ลาเวนเดอร์', cost: 40, color: Color(0xFFDDD6EC)),
    const RoomItem(id: 'wall_night', slot: RoomSlot.wall, name: 'น้ำเงินยามค่ำ', cost: 60, color: Color(0xFF2E3650)),
    // พื้น
    const RoomItem(id: 'floor_wood', slot: RoomSlot.floor, name: 'ไม้อ่อน', cost: 0, color: Color(0xFFC9A57A)),
    const RoomItem(id: 'floor_dark', slot: RoomSlot.floor, name: 'ไม้เข้ม', cost: 25, color: Color(0xFF8A6444)),
    const RoomItem(id: 'floor_grey', slot: RoomSlot.floor, name: 'คอนกรีต', cost: 25, color: Color(0xFFA9A9A9)),
    const RoomItem(id: 'floor_green', slot: RoomSlot.floor, name: 'เขียวสนาม', cost: 40, color: Color(0xFF7FA087)),
    const RoomItem(id: 'floor_white', slot: RoomSlot.floor, name: 'ขาวสะอาด', cost: 40, color: Color(0xFFE9E6DF)),
    const RoomItem(id: 'floor_black', slot: RoomSlot.floor, name: 'ไม้ดำ', cost: 60, color: Color(0xFF3B3532)),
    // พรม
    _noneConst(RoomSlot.rug),
    const RoomItem(id: 'rug_red', slot: RoomSlot.rug, name: 'พรมแดง', cost: 20, color: Color(0xFFC2606B)),
    const RoomItem(id: 'rug_blue', slot: RoomSlot.rug, name: 'พรมฟ้า', cost: 20, color: Color(0xFF5C8DB8)),
    const RoomItem(id: 'rug_yellow', slot: RoomSlot.rug, name: 'พรมเหลือง', cost: 30, color: Color(0xFFE3B94F)),
    const RoomItem(id: 'rug_purple', slot: RoomSlot.rug, name: 'พรมม่วง', cost: 30, color: Color(0xFF8F7AB8)),
    const RoomItem(id: 'rug_black', slot: RoomSlot.rug, name: 'พรมดำ', cost: 40, color: Color(0xFF2B2B2B)),
    // ที่นั่ง/นอน
    _noneConst(RoomSlot.seat),
    const RoomItem(id: 'seat_wood', slot: RoomSlot.seat, name: 'เก้าอี้ไม้', cost: 0, icon: Icons.event_seat_rounded, color: Color(0xFF9B7653)),
    const RoomItem(id: 'seat_armchair', slot: RoomSlot.seat, name: 'เก้าอี้นวม', cost: 40, icon: Icons.chair_rounded, color: Color(0xFFB5627A)),
    const RoomItem(id: 'seat_sofa', slot: RoomSlot.seat, name: 'โซฟาเล็ก', cost: 60, icon: Icons.weekend_rounded, color: Color(0xFF5C8DB8)),
    const RoomItem(id: 'seat_bed', slot: RoomSlot.seat, name: 'เตียงนอน', cost: 100, icon: Icons.bed_rounded, color: Color(0xFF8F7AB8)),
    // มุมกิจกรรม
    _noneConst(RoomSlot.desk),
    const RoomItem(id: 'desk_work', slot: RoomSlot.desk, name: 'โต๊ะทำงาน', cost: 40, icon: Icons.desk_rounded, color: Color(0xFF7A5C3E)),
    const RoomItem(id: 'desk_books', slot: RoomSlot.desk, name: 'มุมหนังสือ', cost: 50, icon: Icons.menu_book_rounded, color: Color(0xFFB0793B)),
    const RoomItem(id: 'desk_pc', slot: RoomSlot.desk, name: 'คอมพิวเตอร์', cost: 70, icon: Icons.computer_rounded, color: Color(0xFF4A5568)),
    const RoomItem(id: 'desk_game', slot: RoomSlot.desk, name: 'มุมเกม', cost: 90, icon: Icons.sports_esports_rounded, color: Color(0xFF6B5BB5)),
    const RoomItem(id: 'desk_piano', slot: RoomSlot.desk, name: 'มุมดนตรี', cost: 90, icon: Icons.piano_rounded, color: Color(0xFF2B2B2B)),
    // ต้นไม้
    _noneConst(RoomSlot.plant),
    const RoomItem(id: 'plant_flower', slot: RoomSlot.plant, name: 'ดอกไม้เล็ก', cost: 15, icon: Icons.local_florist_rounded, color: Color(0xFFD9638C)),
    const RoomItem(id: 'plant_grass', slot: RoomSlot.plant, name: 'กอหญ้า', cost: 20, icon: Icons.grass_rounded, color: Color(0xFF5E9E6B)),
    const RoomItem(id: 'plant_tree', slot: RoomSlot.plant, name: 'ต้นไม้ใหญ่', cost: 35, icon: Icons.park_rounded, color: Color(0xFF3F8A55)),
    const RoomItem(id: 'plant_forest', slot: RoomSlot.plant, name: 'ต้นสน', cost: 50, icon: Icons.forest_rounded, color: Color(0xFF2F6E47)),
    // ของแขวนผนัง
    _noneConst(RoomSlot.wallArt),
    const RoomItem(id: 'art_frame', slot: RoomSlot.wallArt, name: 'กรอบรูป', cost: 20, icon: Icons.image_rounded, color: Color(0xFF8A6A4A)),
    const RoomItem(id: 'art_clock', slot: RoomSlot.wallArt, name: 'นาฬิกา', cost: 25, icon: Icons.schedule_rounded, color: Color(0xFF4A5568)),
    const RoomItem(id: 'art_poster', slot: RoomSlot.wallArt, name: 'โปสเตอร์ศิลปะ', cost: 30, icon: Icons.palette_rounded, color: Color(0xFFC2606B)),
    const RoomItem(id: 'art_moon', slot: RoomSlot.wallArt, name: 'ดวงจันทร์', cost: 40, icon: Icons.nightlight_round, color: Color(0xFFD9B04A)),
    const RoomItem(id: 'art_star', slot: RoomSlot.wallArt, name: 'ดาวประดับ', cost: 40, icon: Icons.star_rounded, color: Color(0xFFE3B94F)),
    // สัตว์เลี้ยง
    _noneConst(RoomSlot.pet),
    const RoomItem(id: 'pet_fish', slot: RoomSlot.pet, name: 'ปลา', cost: 40, icon: Icons.set_meal_rounded, color: Color(0xFF3F9BC4)),
    const RoomItem(id: 'pet_bird', slot: RoomSlot.pet, name: 'นกน้อย', cost: 50, icon: Icons.flutter_dash_rounded, color: Color(0xFF4FA3D9)),
    const RoomItem(id: 'pet_cat', slot: RoomSlot.pet, name: 'แมว', cost: 60, icon: Icons.pets_rounded, color: Color(0xFFD98A3D)),
    const RoomItem(id: 'pet_bunny', slot: RoomSlot.pet, name: 'กระต่าย', cost: 60, icon: Icons.cruelty_free_rounded, color: Color(0xFF9A8F8F)),
    // เพศ
    const RoomItem(id: 'body_neutral', slot: RoomSlot.body, name: 'ไม่ระบุ', cost: 0, icon: Icons.person_rounded, color: Color(0xFF7A8794), style: 'neutral'),
    const RoomItem(id: 'body_male', slot: RoomSlot.body, name: 'ชาย', cost: 0, icon: Icons.male_rounded, color: Color(0xFF4F86C6), style: 'male'),
    const RoomItem(id: 'body_female', slot: RoomSlot.body, name: 'หญิง', cost: 0, icon: Icons.female_rounded, color: Color(0xFFD9638C), style: 'female'),
    // สีผิว
    const RoomItem(id: 'skin_1', slot: RoomSlot.skin, name: 'ขาวอมชมพู', cost: 0, color: Color(0xFFF8DDC4)),
    const RoomItem(id: 'skin_2', slot: RoomSlot.skin, name: 'เบจ', cost: 0, color: Color(0xFFF2C9A5)),
    const RoomItem(id: 'skin_3', slot: RoomSlot.skin, name: 'น้ำผึ้ง', cost: 0, color: Color(0xFFD9A87C)),
    const RoomItem(id: 'skin_4', slot: RoomSlot.skin, name: 'แทน', cost: 0, color: Color(0xFFB97D56)),
    const RoomItem(id: 'skin_5', slot: RoomSlot.skin, name: 'เข้ม', cost: 0, color: Color(0xFF8A5A3C)),
    // ทรงผม
    const RoomItem(id: 'hs_short', slot: RoomSlot.hairStyle, name: 'ผมสั้น', cost: 0, icon: Icons.face_rounded, color: Color(0xFF6B7A8F), style: 'short'),
    const RoomItem(id: 'hs_long', slot: RoomSlot.hairStyle, name: 'ผมยาว', cost: 0, icon: Icons.face_rounded, color: Color(0xFF6B7A8F), style: 'long'),
    const RoomItem(id: 'hs_bob', slot: RoomSlot.hairStyle, name: 'ผมบ็อบ', cost: 0, icon: Icons.face_rounded, color: Color(0xFF6B7A8F), style: 'bob'),
    const RoomItem(id: 'hs_bun', slot: RoomSlot.hairStyle, name: 'ผมมวย', cost: 0, icon: Icons.face_rounded, color: Color(0xFF6B7A8F), style: 'bun'),
    const RoomItem(id: 'hs_messy', slot: RoomSlot.hairStyle, name: 'ผมชี้ฟู', cost: 0, icon: Icons.face_rounded, color: Color(0xFF6B7A8F), style: 'messy'),
    // สีผม
    const RoomItem(id: 'hair_1', slot: RoomSlot.hairColor, name: 'ดำน้ำตาล', cost: 0, color: Color(0xFF3B2F2F)),
    const RoomItem(id: 'hair_2', slot: RoomSlot.hairColor, name: 'น้ำตาล', cost: 0, color: Color(0xFF6B4226)),
    const RoomItem(id: 'hair_3', slot: RoomSlot.hairColor, name: 'บลอนด์', cost: 0, color: Color(0xFFC9A24B)),
    const RoomItem(id: 'hair_4', slot: RoomSlot.hairColor, name: 'แดงส้ม', cost: 0, color: Color(0xFFA33B2B)),
    const RoomItem(id: 'hair_5', slot: RoomSlot.hairColor, name: 'เทาเงิน', cost: 0, color: Color(0xFF9A9A9A)),
    const RoomItem(id: 'hair_6', slot: RoomSlot.hairColor, name: 'ม่วง', cost: 0, color: Color(0xFF7C5CB5)),
    const RoomItem(id: 'hair_7', slot: RoomSlot.hairColor, name: 'ฟ้า', cost: 0, color: Color(0xFF2B7DB5)),
    const RoomItem(id: 'hair_8', slot: RoomSlot.hairColor, name: 'ชมพู', cost: 0, color: Color(0xFFE07BA0)),
    // ชุด
    const RoomItem(id: 'shirt_cream', slot: RoomSlot.shirt, name: 'เสื้อยืดครีม', cost: 0, color: Color(0xFFF1EDE3), style: 'tee'),
    const RoomItem(id: 'shirt_berry', slot: RoomSlot.shirt, name: 'เสื้อยืดเบอร์รี่', cost: 15, color: Color(0xFFB5627A), style: 'tee'),
    const RoomItem(id: 'shirt_blue', slot: RoomSlot.shirt, name: 'เสื้อยืดฟ้า', cost: 15, color: Color(0xFF5C8DB8), style: 'tee'),
    const RoomItem(id: 'shirt_green', slot: RoomSlot.shirt, name: 'เสื้อยืดเขียว', cost: 15, color: Color(0xFF5E9E6B), style: 'tee'),
    const RoomItem(id: 'shirt_yellow', slot: RoomSlot.shirt, name: 'เสื้อยืดเหลือง', cost: 15, color: Color(0xFFE3B94F), style: 'tee'),
    const RoomItem(id: 'shirt_purple', slot: RoomSlot.shirt, name: 'เสื้อยืดม่วง', cost: 20, color: Color(0xFF8F7AB8), style: 'tee'),
    const RoomItem(id: 'shirt_black', slot: RoomSlot.shirt, name: 'เสื้อยืดดำ', cost: 20, color: Color(0xFF2B2B2B), style: 'tee'),
    const RoomItem(id: 'shirt_hoodie_1', slot: RoomSlot.shirt, name: 'ฮู้ดดี้เทา', cost: 40, color: Color(0xFF8A8A8A), style: 'hoodie'),
    const RoomItem(id: 'shirt_hoodie_2', slot: RoomSlot.shirt, name: 'ฮู้ดดี้ชมพูเข้ม', cost: 40, color: Color(0xFFC2606B), style: 'hoodie'),
    const RoomItem(id: 'shirt_hoodie_3', slot: RoomSlot.shirt, name: 'ฮู้ดดี้กรมท่า', cost: 40, color: Color(0xFF2E3650), style: 'hoodie'),
    const RoomItem(id: 'shirt_hoodie_4', slot: RoomSlot.shirt, name: 'ฮู้ดดี้มินต์', cost: 40, color: Color(0xFF7FB69E), style: 'hoodie'),
    const RoomItem(id: 'shirt_hoodie_5', slot: RoomSlot.shirt, name: 'ฮู้ดดี้มัสตาร์ด', cost: 40, color: Color(0xFFD9A93A), style: 'hoodie'),
    const RoomItem(id: 'shirt_dress_1', slot: RoomSlot.shirt, name: 'เดรสชมพู', cost: 50, color: Color(0xFFF2A7B8), style: 'dress'),
    const RoomItem(id: 'shirt_dress_2', slot: RoomSlot.shirt, name: 'เดรสแดง', cost: 50, color: Color(0xFFC2404B), style: 'dress'),
    const RoomItem(id: 'shirt_dress_3', slot: RoomSlot.shirt, name: 'เดรสฟ้า', cost: 50, color: Color(0xFF6FA3D0), style: 'dress'),
    const RoomItem(id: 'shirt_dress_4', slot: RoomSlot.shirt, name: 'เดรสลิลลี่', cost: 50, color: Color(0xFFB7A1DC), style: 'dress'),
    const RoomItem(id: 'shirt_dress_5', slot: RoomSlot.shirt, name: 'เดรสดำ', cost: 50, color: Color(0xFF2B2B2B), style: 'dress'),
    const RoomItem(id: 'shirt_dress_6', slot: RoomSlot.shirt, name: 'เดรสเหลือง', cost: 50, color: Color(0xFFF0D26A), style: 'dress'),
    const RoomItem(id: 'shirt_suit_1', slot: RoomSlot.shirt, name: 'สูทดำ', cost: 80, color: Color(0xFF2B2B2B), color2: Color(0xFFC2404B), style: 'suit'),
    const RoomItem(id: 'shirt_suit_2', slot: RoomSlot.shirt, name: 'สูทกรมท่า', cost: 80, color: Color(0xFF2E3650), color2: Color(0xFFD9B04A), style: 'suit'),
    const RoomItem(id: 'shirt_suit_3', slot: RoomSlot.shirt, name: 'สูทเทา', cost: 80, color: Color(0xFF7A7A7A), color2: Color(0xFF2E3650), style: 'suit'),
    const RoomItem(id: 'shirt_stripe_1', slot: RoomSlot.shirt, name: 'เสื้อลายกรมท่า', cost: 35, color: Color(0xFF2E3650), color2: Color(0xFFF1EDE3), style: 'stripe'),
    const RoomItem(id: 'shirt_stripe_2', slot: RoomSlot.shirt, name: 'เสื้อลายแดง', cost: 35, color: Color(0xFFC2404B), color2: Color(0xFFF1EDE3), style: 'stripe'),
    const RoomItem(id: 'shirt_stripe_3', slot: RoomSlot.shirt, name: 'เสื้อลายเขียว', cost: 35, color: Color(0xFF3F8A55), color2: Color(0xFFF1EDE3), style: 'stripe'),
    const RoomItem(id: 'shirt_stripe_4', slot: RoomSlot.shirt, name: 'เสื้อลายดำ', cost: 35, color: Color(0xFF2B2B2B), color2: Color(0xFFF1EDE3), style: 'stripe'),
    const RoomItem(id: 'shirt_overalls_1', slot: RoomSlot.shirt, name: 'ชุดเอี๊ยมยีนส์', cost: 45, color: Color(0xFF4F78A8), color2: Color(0xFFF1EDE3), style: 'overalls'),
    const RoomItem(id: 'shirt_overalls_2', slot: RoomSlot.shirt, name: 'ชุดเอี๊ยมน้ำตาล', cost: 45, color: Color(0xFF8A6444), color2: Color(0xFFF2D7DD), style: 'overalls'),
    const RoomItem(id: 'shirt_overalls_3', slot: RoomSlot.shirt, name: 'ชุดเอี๊ยมชมพู', cost: 45, color: Color(0xFFF2A7B8), color2: Color(0xFFFFFFFF), style: 'overalls'),
    // ของสวมใส่
    _noneConst(RoomSlot.accessory),
    const RoomItem(id: 'acc_glasses', slot: RoomSlot.accessory, name: 'แว่นตา', cost: 20, icon: Icons.visibility_rounded, color: Color(0xFF2B2B2B)),
    const RoomItem(id: 'acc_headphones', slot: RoomSlot.accessory, name: 'หูฟัง', cost: 30, icon: Icons.headphones_rounded, color: Color(0xFFC2606B)),
    const RoomItem(id: 'acc_grad', slot: RoomSlot.accessory, name: 'หมวกบัณฑิต', cost: 40, icon: Icons.school_rounded, color: Color(0xFF2B2B2B)),
    const RoomItem(id: 'acc_heart', slot: RoomSlot.accessory, name: 'โบว์หัวใจ', cost: 25, icon: Icons.favorite_rounded, color: Color(0xFFE0668B)),
    const RoomItem(id: 'acc_flower', slot: RoomSlot.accessory, name: 'ดอกไม้ทัดหู', cost: 30, icon: Icons.local_florist_rounded, color: Color(0xFFD9638C)),
    const RoomItem(id: 'acc_crown', slot: RoomSlot.accessory, name: 'มงกุฎ', cost: 100, icon: Icons.workspace_premium_rounded, color: Color(0xFFE3B94F)),
    const RoomItem(id: 'acc_sparkle', slot: RoomSlot.accessory, name: 'ประกายดาว', cost: 50, icon: Icons.auto_awesome_rounded, color: Color(0xFFE3B94F)),
  ];

  static RoomItem _noneConst(RoomSlot s) => _none(s);

  static List<RoomItem> forSlot(RoomSlot s) =>
      all.where((i) => i.slot == s).toList();

  static RoomItem? byId(String id) {
    for (final i in all) {
      if (i.id == id) return i;
    }
    return null;
  }

  /// ค่าตั้งต้นที่ใส่อยู่ตอนเริ่ม
  static const Map<RoomSlot, String> defaults = {
    RoomSlot.wall: 'wall_cream',
    RoomSlot.floor: 'floor_wood',
    RoomSlot.seat: 'seat_wood',
    RoomSlot.shirt: 'shirt_cream',
    RoomSlot.body: 'body_neutral',
    RoomSlot.skin: 'skin_2',
    RoomSlot.hairColor: 'hair_1',
  };
}
