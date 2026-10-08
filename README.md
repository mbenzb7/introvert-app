# Introverter

> ชื่อที่ผู้ใช้เห็นคือ **Introverter** ส่วน id ภายในยังเป็น `introvert_app`
> (ชื่อแพ็กเกจ `pubspec.yaml`, `applicationId` = `com.example.introvert_app`)

## วิธีใช้งานไฟล์เหล่านี้

1. คัดลอกไฟล์ทั้งหมดในโฟลเดอร์นี้ไปวางทับที่โปรเจกต์จริงของคุณที่ `D:\introvert_app`
   (ทับไฟล์เดิมได้เลย โครงสร้างโฟลเดอร์ตรงกัน)
2. รัน `flutter pub get`
3. ตรวจสอบ `android/app/src/main/AndroidManifest.xml` และ
   `android/app/build.gradle.kts` ตามหัวข้อด้านล่าง (ถ้ายังไม่ได้ทำ)
4. รัน `flutter run`

## AndroidManifest.xml

ต้องมี permission เหล่านี้ **เหนือ** `<application>`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT" />
<uses-permission android:name="android.permission.VIBRATE" />
```

และต้องมี receiver เหล่านี้ **ภายใน** `<application>` (ไม่มีแล้วการตั้งเวลาโทรปลอมจะ
เงียบเฉยๆ ไม่มี error แต่ก็ไม่ขึ้นแจ้งเตือนเลย):

```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
```

## android/app/build.gradle.kts (core library desugaring)

```kotlin
android {
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        // ...sourceCompatibility / targetCompatibility ที่มีอยู่แล้ว
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

## android/gradle.properties (แก้ bug ของ Kotlin daemon)

ถ้าเจอ error แบบ `Could not close incremental caches ... is already registered`
ตอน build ให้เพิ่มบรรทัดเหล่านี้ใน `android/gradle.properties`:

```
kotlin.incremental=false
kotlin.compiler.execution.strategy=in-process
org.gradle.parallel=false
```

(เป็น known bug ของ Kotlin Build Tools API daemon ไม่เกี่ยวกับโค้ดของเรา)

## ฟีเจอร์ที่ทำงานได้จริงแล้ว

- **โทรปลอมทันที (Fake Call)**: ตั้งชื่อผู้โทรและเวลาก่อนสายเข้าได้ผ่านไอคอน
  ฟันเฟืองที่มุมขวาของการ์ด (เลือก "ทันที" หรือ "กำหนดเอง" + ใส่จำนวนวินาที/นาทีเอง)
  ใช้ `flutter_local_notifications` ตั้งแจ้งเตือนแบบ full-screen intent
  ตั้งค่าได้ที่แท็บเครื่องมือ ("ตั้งค่าโทรปลอม") และระบบจำค่าที่ตั้งไว้แม้ปิดแอป (`lib/services/fake_call_settings_service.dart`)
  ส่วนหน้าแรกมีแค่ปุ่มกดโทร
- **Social Energy Tracker**: ใช้ข้อมูลจริง ไม่ได้ hardcode
  - เก็บข้อมูลด้วย `shared_preferences` (เครื่องของผู้ใช้เอง ไม่ต้องมี backend)
  - กดปุ่ม "บันทึกว่าเพิ่งเข้าสังคมมา" ทุกครั้งที่ไปเข้าสังคม → พลังงานจะลดลงทีละ ~12%
    (เหลือ 0% ได้จริงถ้ากดครบ) และตัวนับ "ครั้งที่เข้าสังคมวันนี้" จะเพิ่มขึ้น
  - "เวลาพักที่แนะนำ" คำนวณจากจำนวนครั้งที่เข้าสังคมวันนี้ (5 นาทีต่อครั้งแรก
    เพิ่มทีละ 5 นาที สูงสุด 45 นาที)
  - ข้อความสถานะจะเตือนแรงขึ้นเรื่อยๆ และเมื่อพลังงานหมด (0%) จะขึ้นข้อความ
    เร่งด่วน "พลังงานหมดแล้ว รีบกลับไปอยู่ใน safe zone ด่วนๆ"
  - ข้อมูลรีเซ็ตเป็นพลังงานเต็ม (100%) อัตโนมัติทุกวันใหม่ (เทียบวันที่ปัจจุบัน)
  - โค้ดหลักอยู่ที่ `lib/services/social_energy_service.dart`
- **หาเรื่องคุย (Conversation Starter)**: สุ่มคำถามเปิดบทสนทนาเป็นภาษาไทย
  แยกตามหมวด (ทั่วไป / เพื่อนใหม่ / ที่ทำงาน / งานสังคม-ปาร์ตี้) เลือกหมวดผ่าน
  chip แล้วกด "สุ่มหัวข้อใหม่" ได้เรื่อยๆ — ไม่ใช้ AI/API ใดๆ เป็น static list
  ทั้งหมด (โค้ดอยู่ที่ `lib/data/conversation_starters.dart`)
  - มีเมธอด `customStarters(topic)` เตรียมไว้สำหรับฟีเจอร์ "ใส่หัวข้อ custom เอง"
    ใน version Pro ในอนาคต แต่ยังไม่ได้ผูกกับ UI ตอนนี้
- **ปุ่มฉุกเฉิน (Panic Button)**: แบบฝึกหายใจ 2 จังหวะ (หายใจเข้า 4 วิ / หายใจออก 4 วิ)
  วนลูปพร้อมวงกลม animation ขยาย-หด ด้านล่างมีข้อความ "ขอตัว" แบบสุภาพให้สุ่มใหม่
  หรือกด "คัดลอก" ไปวางในแชทได้ทันที (โค้ดอยู่ที่ `lib/screens/panic_screen.dart`,
  `lib/data/panic_excuses.dart`)
- **บันทึกประจำวัน (Journal)**: พิมพ์บันทึกของวันนี้ได้จากหน้าแรกโดยตรง กด "บันทึก"
  แล้วเก็บด้วย `shared_preferences` ต่อวัน ดูประวัติย้อนหลังทั้งหมดได้จากลิงก์
  "ดูบันทึกย้อนหลัง" (โค้ดอยู่ที่ `lib/services/journal_service.dart`,
  `lib/screens/journal_history_screen.dart`)
- **บทความ (Articles / wellness content)**: บทความสั้นๆ ภาษาไทย 6 เรื่อง
  เกี่ยวกับการดูแลตัวเองสำหรับคน introvert (เช่น social battery, การปฏิเสธ,
  เวลาอยู่คนเดียว) กดจากแท็บ "บทความ" ที่ bottom nav เข้าไปดูรายละเอียดได้
  เป็น static content ในแอป ยังไม่มี backend/CMS (โค้ดอยู่ที่
  `lib/data/articles.dart`, `lib/screens/articles_screen.dart`,
  `lib/screens/article_detail_screen.dart`)

## Login (Firebase Auth)

ตั้งค่า Firebase เรียบร้อยแล้ว (`lib/firebase_options.dart`, `android/app/google-services.json`
สร้างด้วย `flutterfire configure`) รองรับสมัคร/เข้าสู่ระบบด้วย Email/Password
(`lib/services/auth_service.dart`, `lib/screens/auth_screen.dart`)
ส่วน Google Sign-In ยังไม่ได้ทำ (ต้องเพิ่ม SHA-1 fingerprint ใน Firebase project)

- **เช็คอินรายวัน**: การ์ดบนหน้าแรก ได้คะแนนตามจำนวนวันต่อเนื่อง (วัน 1-10 = 1 คะแนน,
  11-20 = 2 ... สูงสุด 5 คะแนน/วัน) ปรับกติกาที่ `lib/services/check_in_service.dart`
  (คะแนนไว้แลก Wallpaper/Theme ในอนาคต — ตอนนี้เก็บในเครื่องอย่างเดียว)
  ตอนรันแบบ debug กดค้างที่หัวข้อ "เช็คอินรายวัน" เพื่อรีเซ็ตข้อมูลทดสอบได้
- **แท็บโปรไฟล์**: สรุปการเข้าสังคมย้อนหลัง (7 วัน/30 วัน/12 เดือน, กราฟแท่ง, วันที่เยอะสุด),
  สถิติ Journal (จำนวน/streak) และจำนวนครั้งที่ใช้ปุ่มฉุกเฉิน, ตั้งค่าพลังงานทางสังคม
  (% ที่ลดต่อครั้ง, เวลาพักแนะนำ), ส่งออก (คัดลอกเป็นข้อความ)/ลบบันทึกประจำวัน, About
  - ประวัติการเข้าสังคมและสถิติปุ่มฉุกเฉิน **เริ่มเก็บตั้งแต่เวอร์ชันนี้** ข้อมูลก่อนหน้านั้นไม่มีประวัติ
  - เลขเวอร์ชันในหน้า About อยู่ที่ `lib/constants/app_info.dart` (แก้ให้ตรงกับ `pubspec.yaml`)
- **บทความ**: แสดงเป็นกริด 2 คอลัมน์สูงเท่ากัน มีตัวกรองตามหมวด และเป็นแท็บจริงที่ยังเห็นแถบเมนูล่าง

- **แท็บเครื่องมือ**: รวมโทรปลอม, ปุ่มฉุกเฉิน, หาเรื่องคุย และแบบทดสอบ Introvert–Extrovert (`lib/screens/tools_screen.dart`)
- **แบบทดสอบ Introvert–Extrovert**: 12 ข้อ (เขียนข้อคำถามเอง ไม่ใช่ข้อสอบ MBTI® ทางการ) ได้ผลเป็น % Introvert
  พร้อมข้อความ 3 แบบ (Introvert / Ambivert / ค่อนไปทาง Extrovert) และแสดงผลล่าสุดในหน้าโปรไฟล์
  (`lib/data/personality_quiz.dart`, `lib/screens/personality_quiz_screen.dart`, `lib/widgets/personality_card.dart`)
- **รูปโปรไฟล์**: เลือกจากแกลเลอรี/ถ่ายรูป เก็บในเครื่อง (ใช้ `image_picker`, `path_provider`)

## จุดที่ยังต้องต่อยอด

- ระบบแลก Wallpaper/Theme ด้วยคะแนนเช็คอิน และ sync คะแนน/ข้อมูลกับบัญชี (Firebase)
- Conversation Starter แบบใส่หัวข้อ custom เอง (เช่น "เรื่องถ่ายภาพฟิล์ม")
  วางแผนไว้สำหรับ version Pro — backend (template) เตรียมไว้แล้วแต่ยังไม่ผูก UI
- เสียงเรียกเข้ายังใช้เสียงแจ้งเตือนมาตรฐานของระบบ ยังไม่ได้ทำเสียงโทรศัพท์จริง
- `AndroidScheduleMode.alarmClock` ถูกใช้เพื่อความแน่นอนของการแจ้งเตือน
  (ผู้ใช้จะเห็นไอคอนนาฬิกาปลุกเล็กๆ ที่สถานะบาร์ ซึ่งเป็นพฤติกรรมปกติของโหมดนี้)
- ยังไม่เชื่อม Firebase (วางแผนไว้สำหรับ sync ข้ามอุปกรณ์ในอนาคต)
- ข้อมูลทั้งหมด (Journal, พลังงาน, คะแนนเช็คอิน) เก็บเป็น local-only ยังไม่มีการ sync/backup
