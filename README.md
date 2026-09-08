# วิธีใช้ไฟล์ชุดนี้

1. สร้างโปรเจกต์ Flutter ใหม่ก่อน (ถ้ายังไม่ได้ทำ):
   ```
   flutter create introvert_app
   cd introvert_app
   ```

2. เปิดไฟล์ `pubspec.yaml` ในโปรเจกต์ที่สร้างไว้ แล้วคัดลอกส่วน `dependencies:`
   จากไฟล์ `pubspec.yaml` ในชุดนี้ไปวางทับ (เพิ่ม `google_fonts` และ `cupertino_icons`)

3. คัดลอกโฟลเดอร์ `lib/` ทั้งหมดจากชุดนี้ไปทับโฟลเดอร์ `lib/` ในโปรเจกต์ของคุณ
   (จะได้ไฟล์: `main.dart`, `theme/app_colors.dart`, `theme/app_text_styles.dart`,
   `widgets/energy_gauge.dart`, `screens/home_screen.dart`)

4. รันคำสั่งเพื่อโหลด package ที่เพิ่มเข้ามา:
   ```
   flutter pub get
   ```

5. รันแอป:
   ```
   flutter run
   ```

## โครงสร้างไฟล์

```
lib/
  main.dart                    -> จุดเริ่มต้นแอป, ตั้ง theme
  theme/
    app_colors.dart            -> สีทั้งหมดของแอป (โทนเดียวกับ mockup)
    app_text_styles.dart       -> ฟอนต์ Noto Serif Thai + IBM Plex Sans Thai
  widgets/
    energy_gauge.dart          -> วงกลม % พลังงานทางสังคม พร้อมแอนิเมชัน
  screens/
    home_screen.dart           -> หน้าแรกทั้งหมด ประกอบทุกส่วนเข้าด้วยกัน
```

## จุดที่ยังต้องต่อยอด

- ปุ่ม "โทรปลอมทันที" ตอนนี้แค่โชว์ snackbar ยังไม่โทรจริง
  ขั้นต่อไปคือเชื่อมกับ `flutter_local_notifications` เพื่อสร้างการแจ้งเตือน/หน้าจอ
  เต็มจอที่หน้าตาเหมือนสายเรียกเข้าจริงตามเวลาที่เลือกในปุ่ม chip
- ตัวเลข 58%, "3 ครั้ง", "20 นาที" เป็นข้อมูลตัวอย่างที่ hardcode ไว้
  ขั้นต่อไปคือต่อกับ state จริงหรือ Firebase
