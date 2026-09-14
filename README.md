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

## ตั้งค่าเพิ่มเติมสำหรับฟีเจอร์ Fake Call (สำคัญ ต้องทำก่อนรัน)

เปิดไฟล์ `android/app/src/main/AndroidManifest.xml` ในโปรเจกต์ของคุณ
(คนละไฟล์กับที่อยู่ในชุดนี้ — เป็นไฟล์ที่ `flutter create` สร้างไว้ให้อัตโนมัติ)
แล้วเพิ่ม permission เหล่านี้ไว้เหนือแท็ก `<application>`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT"/>
<uses-permission android:name="android.permission.VIBRATE"/>
```

ถ้าไม่เพิ่มส่วนนี้ แจ้งเตือนจะไม่มีสิทธิ์แสดงผลแบบเต็มจอ (full-screen intent)
ซึ่งเป็นหัวใจของฟีเจอร์นี้

## จุดที่ยังต้องต่อยอด

- ปุ่ม "โทรปลอมทันที" ตอนนี้ตั้งเวลาแจ้งเตือนจริงแล้วผ่าน `flutter_local_notifications`
  เมื่อแตะแจ้งเตือนจะเปิดหน้าจอ `FakeCallScreen` ที่หน้าตาเหมือนสายเรียกเข้า
  ปุ่ม "ทันที" ตั้งไว้ที่ 5 วินาทีเพื่อให้ทดสอบเห็นผลเร็ว
- ชื่อผู้โทร "แม่" ยัง hardcode ไว้ในโค้ด — ขั้นต่อไปควรให้ผู้ใช้ตั้งชื่อเองได้
- ตัวเลข 58%, "3 ครั้ง", "20 นาที" เป็นข้อมูลตัวอย่างที่ hardcode ไว้
  ขั้นต่อไปคือต่อกับ state จริงหรือ Firebase
- เสียง ringtone ยังใช้เสียงแจ้งเตือนปกติของระบบ ยังไม่ใช่เสียงโทรศัพท์จริง
  ถ้าต้องการเสียงเรียกเข้าแบบเฉพาะ ต้องเพิ่มไฟล์เสียงเข้า `android/app/src/main/res/raw/`
  แล้วอ้างอิงใน `AndroidNotificationDetails(sound: ...)`
