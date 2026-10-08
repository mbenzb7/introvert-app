import 'package:flutter/material.dart';
import '../data/room_items.dart';
import '../services/room_service.dart';

/// ฉากห้องแบบ 2D วาดด้วย widget ล้วนๆ (ไม่ใช้ไฟล์ภาพ)
/// ตำแหน่งของแต่ละชิ้นคิดเป็นสัดส่วนของความกว้าง จึงปรับตามขนาดหน้าจอได้
class RoomScene extends StatelessWidget {
  const RoomScene({super.key, required this.state});

  final RoomState state;

  Color _skyColor(int hour, {required bool night}) {
    if (night) return const Color(0xFF1F2A4A);
    if (hour >= 17) return const Color(0xFFF2A777);
    return const Color(0xFF8EC5E8);
  }

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final night = hour >= 19 || hour < 6;

    final wall = state.equippedItem(RoomSlot.wall)?.color ??
        const Color(0xFFEDE4D3);
    final floor = state.equippedItem(RoomSlot.floor)?.color ??
        const Color(0xFFC9A57A);
    final rug = state.equippedItem(RoomSlot.rug);
    final seat = state.equippedItem(RoomSlot.seat);
    final desk = state.equippedItem(RoomSlot.desk);
    final plant = state.equippedItem(RoomSlot.plant);
    final art = state.equippedItem(RoomSlot.wallArt);
    final pet = state.equippedItem(RoomSlot.pet);
    final acc = state.equippedItem(RoomSlot.accessory);

    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      final h = w * 0.82;
      final wallH = h * 0.62;
      final floorH = h - wallH;
      final floorY = wallH + floorH * 0.55; // เส้นที่ของวางพื้นยืนอยู่

      Widget icon(IconData i, Color col, double size) =>
          Icon(i, size: size, color: col);

      Widget at(double x, double bottomY, double size, Widget child) {
        return Positioned(
          left: w * x - size / 2,
          top: bottomY - size,
          width: size,
          height: size,
          child: FittedBox(child: child),
        );
      }

      return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(
            children: [
              // ผนัง + พื้น
              Positioned(
                left: 0, top: 0, width: w, height: wallH,
                child: ColoredBox(color: wall),
              ),
              Positioned(
                left: 0, top: wallH, width: w, height: floorH,
                child: ColoredBox(color: floor),
              ),
              // แนวกันชนผนัง
              Positioned(
                left: 0, top: wallH - 5, width: w, height: 5,
                child: ColoredBox(color: Colors.black.withOpacity(.12)),
              ),
              // หน้าต่าง (ท้องฟ้าเปลี่ยนตามเวลาจริง)
              Positioned(
                left: w * 0.07,
                top: wallH * 0.14,
                width: w * 0.2,
                height: wallH * 0.5,
                child: Container(
                  decoration: BoxDecoration(
                    color: _skyColor(hour, night: night),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: night
                      ? const Align(
                          alignment: Alignment(.4, -.4),
                          child: Icon(Icons.nightlight_round,
                              size: 16, color: Color(0xFFF1E3A8)),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              // ของแขวนผนัง
              if (art != null && art.icon != null)
                at(0.5, wallH * 0.62, w * 0.14,
                    icon(art.icon!, art.color ?? Colors.brown, 40)),
              // พรม
              if (rug != null)
                Positioned(
                  left: w * 0.5 - w * 0.22,
                  top: floorY - floorH * 0.12,
                  width: w * 0.44,
                  height: floorH * 0.36,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: rug.color,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
              // ที่นั่ง / มุมกิจกรรม
              if (seat != null && seat.icon != null)
                at(0.2, floorY + floorH * 0.18, w * 0.2,
                    icon(seat.icon!, seat.color ?? Colors.brown, 56)),
              if (desk != null && desk.icon != null)
                at(0.8, floorY + floorH * 0.18, w * 0.2,
                    icon(desk.icon!, desk.color ?? Colors.brown, 56)),
              if (plant != null && plant.icon != null)
                at(0.35, floorY + floorH * 0.02, w * 0.12,
                    icon(plant.icon!, plant.color ?? Colors.green, 40)),
              // ตัวละคร
              _character(w, floorY + floorH * 0.28, state, acc),
              // สัตว์เลี้ยง (อยู่ด้านหน้า)
              if (pet != null && pet.icon != null)
                at(0.68, floorY + floorH * 0.4, w * 0.1,
                    icon(pet.icon!, pet.color ?? Colors.brown, 32)),
            ],
          ),
        ),
      );
    });
  }

  /// ตัวละครเรียบง่าย: เพศ/สีผิว/ทรงผม/สีผม/ชุด/ของสวมใส่ เปลี่ยนได้ทั้งหมด
  Widget _character(double w, double baseY, RoomState st, RoomItem? acc) {
    final u = w / 360; // หน่วยย่อ-ขยายตามความกว้าง
    final gender = st.gender;
    final skin = st.equippedItem(RoomSlot.skin)?.color ?? const Color(0xFFF2C9A5);
    final hair = st.equippedItem(RoomSlot.hairColor)?.color ?? const Color(0xFF3B2F2F);
    final hairStyle = st.equippedItem(RoomSlot.hairStyle)?.style ?? 'short';
    final outfit = st.equippedItem(RoomSlot.shirt);
    final style = outfit?.style ?? 'tee';
    final main = outfit?.color ?? const Color(0xFFF1EDE3);
    final second = outfit?.color2;

    final headD = 30 * u;
    final bodyW = (gender == 'male' ? 38 : gender == 'female' ? 31 : 34) * u;
    final bodyH = 36 * u;
    final legH = style == 'dress' ? 8 * u : 14 * u;
    final cw = 64 * u; // ความกว้างพื้นที่วาดตัวละคร
    final cx = cw / 2;
    final totalH = headD + bodyH + legH + 2 * u;
    final bodyTop = headD - 2 * u;
    final lower = style == 'dress' ? bodyH + 6 * u : bodyH;
    final skirtW = bodyW + 12 * u;

    Widget box({
      required double left,
      required double top,
      required double width,
      required double height,
      required Color color,
      BorderRadius? radius,
      BoxShape shape = BoxShape.rectangle,
      Border? border,
    }) {
      return Positioned(
        left: left,
        top: top,
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            shape: shape,
            borderRadius: shape == BoxShape.circle ? null : radius,
            border: border,
          ),
        ),
      );
    }

    final children = <Widget>[];

    // ผมด้านหลัง (ผมยาว/บ็อบ)
    if (hairStyle == 'long') {
      children.add(box(
          left: cx - headD / 2 - 3 * u, top: headD * 0.15,
          width: headD + 6 * u, height: headD * 1.45, color: hair,
          radius: BorderRadius.circular(14 * u)));
    } else if (hairStyle == 'bob') {
      children.add(box(
          left: cx - headD / 2 - 3 * u, top: headD * 0.2,
          width: headD + 6 * u, height: headD * 0.95, color: hair,
          radius: BorderRadius.circular(12 * u)));
    }

    // ฮู้ดด้านหลังคอ
    if (style == 'hoodie') {
      children.add(box(
          left: cx - bodyW / 2 - 2 * u, top: bodyTop - 4 * u,
          width: bodyW + 4 * u, height: 14 * u, color: main,
          radius: BorderRadius.circular(10 * u),
          border: Border.all(color: Colors.black.withOpacity(.14))));
    }

    // ตัว/ชุด
    final bodyBorder = Border.all(color: Colors.black.withOpacity(.14));
    if (style == 'dress') {
      children.add(box(
          left: cx - skirtW / 2, top: bodyTop + bodyH * 0.45,
          width: skirtW, height: lower - bodyH * 0.45, color: main,
          radius: BorderRadius.vertical(
              top: Radius.circular(4 * u), bottom: Radius.circular(10 * u)),
          border: bodyBorder));
      children.add(box(
          left: cx - bodyW / 2, top: bodyTop, width: bodyW,
          height: bodyH * 0.6, color: main,
          radius: BorderRadius.vertical(top: Radius.circular(12 * u)),
          border: bodyBorder));
    } else if (style == 'stripe') {
      children.add(Positioned(
        left: cx - bodyW / 2, top: bodyTop, width: bodyW, height: bodyH,
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(12 * u), bottom: Radius.circular(6 * u)),
          child: Column(
            children: [
              for (var i = 0; i < 6; i++)
                Expanded(
                  child: ColoredBox(
                      color: i.isEven ? main : (second ?? Colors.white),
                      child: const SizedBox.expand()),
                ),
            ],
          ),
        ),
      ));
    } else if (style == 'overalls') {
      children.add(box(
          left: cx - bodyW / 2, top: bodyTop, width: bodyW, height: bodyH,
          color: second ?? const Color(0xFFF1EDE3),
          radius: BorderRadius.vertical(
              top: Radius.circular(12 * u), bottom: Radius.circular(6 * u)),
          border: bodyBorder));
      children.add(box(
          left: cx - bodyW / 2, top: bodyTop + bodyH * 0.5, width: bodyW,
          height: bodyH * 0.5, color: main,
          radius: BorderRadius.vertical(bottom: Radius.circular(6 * u))));
      for (final dx in [bodyW * 0.18, bodyW * 0.68]) {
        children.add(box(
            left: cx - bodyW / 2 + dx, top: bodyTop + 2 * u, width: 5 * u,
            height: bodyH * 0.55, color: main,
            radius: BorderRadius.circular(2 * u)));
      }
    } else {
      // tee / hoodie / suit
      children.add(box(
          left: cx - bodyW / 2, top: bodyTop, width: bodyW, height: bodyH,
          color: main,
          radius: BorderRadius.vertical(
              top: Radius.circular(12 * u), bottom: Radius.circular(6 * u)),
          border: bodyBorder));
      if (style == 'hoodie') {
        children.add(box(
            left: cx - 9 * u, top: bodyTop + bodyH * 0.6, width: 18 * u,
            height: 9 * u, color: Colors.black.withOpacity(.1),
            radius: BorderRadius.circular(4 * u)));
      }
      if (style == 'suit') {
        children.add(box(
            left: cx - 4 * u, top: bodyTop, width: 8 * u, height: bodyH * 0.8,
            color: const Color(0xFFF1EDE3),
            radius: BorderRadius.vertical(bottom: Radius.circular(3 * u))));
        children.add(box(
            left: cx - 2 * u, top: bodyTop + 3 * u, width: 4 * u,
            height: bodyH * 0.55, color: second ?? const Color(0xFFC2404B),
            radius: BorderRadius.circular(1.5 * u)));
      }
    }

    // ขา
    final legTop = bodyTop + lower;
    for (final dx in [-9.0, 3.0]) {
      children.add(box(
          left: cx + dx * u, top: legTop - (style == 'dress' ? 0 : 1 * u),
          width: 6 * u, height: legH, color: skin,
          radius: BorderRadius.circular(3 * u)));
    }
    if (style != 'dress') {
      // กางเกง
      for (final dx in [-12.0, 1.0]) {
        children.add(box(
            left: cx + dx * u, top: legTop - 1 * u, width: 11 * u,
            height: legH, color: const Color(0xFF3B4252),
            radius: BorderRadius.circular(4 * u)));
      }
    }

    // หัว
    children.add(box(
        left: cx - headD / 2, top: 0, width: headD, height: headD,
        color: skin, shape: BoxShape.circle));

    // ผมด้านหน้า
    children.add(box(
        left: cx - headD / 2, top: 0, width: headD,
        height: headD * (hairStyle == 'messy' ? 0.5 : 0.42), color: hair,
        radius: BorderRadius.vertical(
            top: Radius.circular(headD / 2),
            bottom: Radius.circular(headD * 0.1))));
    if (hairStyle == 'bun') {
      children.add(box(
          left: cx - 7 * u, top: -8 * u, width: 14 * u, height: 14 * u,
          color: hair, shape: BoxShape.circle));
    } else if (hairStyle == 'messy') {
      for (final dx in [-9.0, 0.0, 9.0]) {
        children.add(box(
            left: cx + (dx - 4) * u, top: -5 * u, width: 8 * u, height: 8 * u,
            color: hair, shape: BoxShape.circle));
      }
    }

    // ตา
    for (final dx in [-6.5, 3.0]) {
      children.add(box(
          left: cx + dx * u, top: headD * 0.58, width: 3.5 * u,
          height: 3.5 * u, color: const Color(0xFF2B2B2B),
          shape: BoxShape.circle));
    }
    if (gender == 'female') {
      // แก้มสีชมพู
      for (final dx in [-10.0, 6.5]) {
        children.add(box(
            left: cx + dx * u, top: headD * 0.72, width: 5 * u, height: 3 * u,
            color: const Color(0x66E07BA0),
            radius: BorderRadius.circular(3 * u)));
      }
    }

    // ของสวมใส่
    if (acc != null && acc.icon != null) {
      final glasses = acc.id == 'acc_glasses';
      final size = glasses ? headD * 0.9 : headD * 0.8;
      children.add(Positioned(
        left: cx - size / 2,
        top: glasses ? headD * 0.42 : -headD * 0.3,
        width: size,
        height: size,
        child: FittedBox(child: Icon(acc.icon, size: 40, color: acc.color)),
      ));
    }

    return Positioned(
      left: w * 0.5 - cw / 2,
      top: baseY - totalH,
      width: cw,
      height: totalH + 4 * u,
      child: Stack(clipBehavior: Clip.none, children: children),
    );
  }
}
