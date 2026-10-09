# Introverter

แอป Flutter (Android) สำหรับคน introvert: โทรปลอมเพื่อขอตัวออกจากสถานการณ์, ติดตามพลังงานทางสังคม,
ปุ่มฉุกเฉิน, บันทึกประจำวัน, บทความ, Badge, ธีมสี และซิงค์ข้อมูลกับบัญชี

> ชื่อที่ผู้ใช้เห็นคือ **Introverter** ส่วน id ภายในยังเป็น `introvert_app`
> (ชื่อแพ็กเกจ `pubspec.yaml`, `applicationId` = `com.mbenzb.introverter`)

## เริ่มต้นใช้งาน

```powershell
flutter pub get
flutter run
```

- ใช้เครื่องมือฟรีทั้งหมด (Firebase แผน Spark)
- เปลี่ยนไฟล์ native/`pubspec.yaml` ต้องรันใหม่ทั้งหมด ส่วนโค้ด Dart ใช้ Hot Reload (`r`) / Hot Restart (`R`)
- ตั้งค่า Firebase แล้ว (`lib/firebase_options.dart`, `android/app/google-services.json`)
  ถ้าเปลี่ยนเครื่อง build ต้องเพิ่ม SHA-1/SHA-256 ของเครื่องนั้นใน Firebase แล้วโหลด `google-services.json` ใหม่
  (ดู SHA ด้วย `keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android`)

# การตั้งค่า Android (ตรวจสอบเมื่อสร้างโปรเจกต์ใหม่)

### AndroidManifest.xml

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

### android/app/build.gradle.kts (core library desugaring)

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

### android/gradle.properties (แก้ bug ของ Kotlin daemon)

ถ้าเจอ error แบบ `Could not close incremental caches ... is already registered`
ตอน build ให้เพิ่มบรรทัดเหล่านี้ใน `android/gradle.properties`:

```
kotlin.incremental=false
kotlin.compiler.execution.strategy=in-process
org.gradle.parallel=false
```

(เป็น known bug ของ Kotlin Build Tools API daemon ไม่เกี่ยวกับโค้ดของเรา)

## ฟีเจอร์

**หน้าแรก**
- **Social Energy Tracker**: กด "บันทึกว่าเพิ่งเข้าสังคมมา" พลังงานลดลงตามที่ตั้งไว้ (ค่าเริ่มต้น ~12% ต่อครั้ง)
  คำนวณเวลาพักแนะนำ รีเซ็ตเต็มทุกวันใหม่ ปรับค่าได้ที่โปรไฟล์ → ตั้งค่าพลังงานทางสังคม
  (`lib/services/social_energy_service.dart`)
- **เช็คอินรายวัน**: ได้คะแนนตามจำนวนวันต่อเนื่อง (สูงสุด 5 คะแนน/วัน) (`lib/services/check_in_service.dart`)
- **โทรปลอม (Fake Call)**: ตั้งชื่อผู้โทรและเวลาก่อนสายเข้า (ทันที หรือกำหนดเอง หน่วยวินาที/นาที ค่าเริ่มต้นเป็นวินาที)
  ใช้ `flutter_local_notifications` แบบ full-screen intent หน้าโทรเข้าใช้สีคงที่แบบโทรศัพท์ทั่วไป ไม่เปลี่ยนตามธีม
  จำการตั้งค่าไว้แม้ปิดแอป (`lib/services/fake_call_settings_service.dart`, `lib/screens/fake_call_screen.dart`)
- **บันทึกประจำวัน (Journal)**: เขียนจากหน้าแรก ดูย้อนหลังได้ (`lib/services/journal_service.dart`)
- ลิงก์ "ดูทั้งหมด" ของเครื่องมือช่วยเหลือพาไปแท็บเครื่องมือ

**แท็บเครื่องมือ**
- โทรปลอม + ตั้งค่า, ปุ่มฉุกเฉิน, หาเรื่องคุย, แบบทดสอบ Introvert–Extrovert (`lib/screens/tools_screen.dart`)
- **ปุ่มฉุกเฉิน (Panic)**: ฝึกหายใจ 4-4 พร้อม animation และประโยค "ขอตัว" สุภาพให้สุ่ม/คัดลอก
- **หาเรื่องคุย**: สุ่มคำถามเปิดบทสนทนาภาษาไทยแยกหมวด (static list ไม่ใช้ AI/API)
- **แบบทดสอบ**: 12 ข้อ ได้ผลเป็น % Introvert (ทำซ้ำได้ทุก 30 วัน) ข้อคำถามเขียนเองไม่ใช่ MBTI® ทางการ

**แท็บบทความ**
- คลังบทความ 56 เรื่อง 4 หมวด (วันแรกเปิดให้อ่าน 10 เรื่อง แล้วทยอยปลดล็อกเพิ่มวันละ 2 เรื่องตามวันที่ในเครื่อง ดู `Articles.baseReleased` / `perDay`) (ทำความเข้าใจตัวเอง / ทักษะสังคม / การทำงาน / ดูแลตัวเอง)
  กริด 2 คอลัมน์ มีตัวกรองตามหมวด สีการ์ดตามธีม (`lib/data/articles.dart`)
  เพิ่มบทความได้โดยเพิ่ม `Article(...)` ท้าย list `Articles.all` (id ต้องไม่ซ้ำ) และคำแปลอังกฤษใน `lib/data/articles_en.dart`
  (`lib/services/article_release_service.dart`)

**แท็บโปรไฟล์**
- บัญชี: สมัคร/เข้าสู่ระบบด้วย **อีเมล+รหัสผ่าน** (ต้องยืนยันอีเมลผ่านลิงก์ ตรวจสถานะอัตโนมัติ) และ **Google Sign-In**
  ถ้ายังไม่ได้ล็อกอิน แอปจะเปิดแท็บโปรไฟล์เป็นแท็บแรก ปุ่มออกจากระบบอยู่ล่างสุดของหน้า
  (`lib/services/auth_service.dart`, `lib/screens/auth_screen.dart`)
- บุคลิกภาพล่าสุด, รูปโปรไฟล์ (เก็บในเครื่อง), สรุปการเข้าสังคมย้อนหลัง (7 วัน/30 วัน/12 เดือน), สถิติ Journal และการใช้ปุ่มฉุกเฉิน
- **Badge**: ราว 70 เหรียญ ตามเช็คอินต่อเนื่อง, ผลทดสอบ, ปุ่มฉุกเฉิน, โทรปลอม, วันพลังงานเกิน 70%, วันที่เขียนบันทึก,
  จำนวนแบบทดสอบ และบทความที่อ่านไม่ซ้ำ ได้คะแนนโบนัสเมื่อปลดล็อก (`lib/services/badge_service.dart`, `lib/screens/badges_screen.dart`)
- **ธีม**: โหมดมืด/สว่าง และธีมสี 19 ธีม (รวมชุดโทนสีล้วนตามอัญมณี 8 ธีม ธีมที่เหลือแลกด้วยคะแนนเช็คอิน)
  ตั้ง `ThemeController.unlockAllForTesting = true` เพื่อปลดล็อกทุกธีมตอนทดลอง (`lib/theme/`, `lib/screens/theme_screen.dart`)
- **ซิงค์กับบัญชี**: ข้อมูลหลักและบันทึกประจำวันซิงค์ผ่าน Cloud Firestore (merge 3 ทาง) ซิงค์เมื่อพับแอป/กลับเข้าแอป
  ต้องยืนยันอีเมลแล้วจึงซิงค์ได้ (`lib/services/sync_service.dart`)
- **ภาษา**: เลือกไทย/English ได้ที่โปรไฟล์ → ตั้งค่า → ภาษา ข้อความในโค้ดเขียนเป็นภาษาไทย แล้วแปลตอนแสดงผลผ่าน `Text`/`tr()` ใน `lib/l10n/app_lang.dart`
  คำแปลอยู่ที่ `lib/l10n/en_dict.dart` (key = ข้อความไทย, `{}` = ค่าที่แทรก) เพิ่มข้อความไทยใหม่แล้วอย่าลืมเพิ่มคำแปล
- **เตือนเช็คอิน**: แจ้งเตือน 21:00 ทุกวันที่ยังไม่ได้เช็คอิน (ตั้งล่วงหน้า 14 วัน และตั้งใหม่ทุกครั้งที่เปิด/ปิดแอปหรือเช็คอิน) (`lib/services/checkin_reminder_service.dart`)
- ตั้งค่า, ส่งออก (คัดลอกข้อความ) / ลบบันทึก, About (เวอร์ชันแก้ที่ `lib/constants/app_info.dart` ให้ตรง `pubspec.yaml`)

## โครงสร้างโปรเจกต์

| โฟลเดอร์ | เนื้อหา |
|---|---|
| `lib/screens/` | หน้าจอทั้งหมด |
| `lib/widgets/` | การ์ด/คอมโพเนนต์ที่ใช้ซ้ำ |
| `lib/services/` | ตรรกะ, เก็บข้อมูล (shared_preferences), auth, sync, badge |
| `lib/data/` | ข้อมูล static: บทความ, แบบทดสอบ, หัวข้อคุย, ประโยคขอตัว |
| `lib/theme/` | พาเลตสี, ธีม, ตัวควบคุมธีม |
| `tool/` | สคริปต์ช่วย (สร้างไอคอน/splash ฯลฯ) |

## ข้อจำกัดที่ทราบ

- รูปโปรไฟล์ไม่ซิงค์ (Firebase Storage ต้องใช้แผนเสียเงิน)
- ไม่มีล็อกอินด้วยเบอร์โทร (SMS ต้องใช้ Firebase แผน Blaze) และยืนยันอีเมลเป็นลิงก์ ไม่ใช่ OTP
- ข้อมูลประวัติก่อนมีฟีเจอร์นั้นๆ ไม่ถูกย้อนนับ (เช่น Badge, ประวัติการเข้าสังคม)
- ไอคอนแอปและ splash ของ Android ใช้สีคงที่ ไม่เปลี่ยนตามธีม
- เสียงเรียกเข้าโทรปลอมใช้เสียงแจ้งเตือนมาตรฐานของระบบ
- `AndroidScheduleMode.alarmClock` ทำให้เห็นไอคอนนาฬิกาปลุกที่สถานะบาร์ (พฤติกรรมปกติ)
- โมดูล Virtual Room ถูกถอดออกจาก UI (ไฟล์ `room_*` ยังอยู่ ไม่ได้ใช้งาน)

## ที่ยังต้องต่อยอด

- ปล่อยผ่าน Google Play (ต้องใช้ AAB: `flutter build appbundle`, ค่าสมัคร $25, privacy policy)
- แลกคะแนนเช็คอินกับธีม/วอลเปเปอร์ (ตอนนี้ปลดล็อกธีมทั้งหมดเพื่อทดสอบ)
- Conversation Starter แบบใส่หัวข้อเอง (เวอร์ชัน Pro)
- เพิ่มบทความในคลัง (ตอนนี้ 56 เรื่อง พอสำหรับปลดล็อกวันละ 2 เรื่องไปอีก ~15 วัน แล้วจะครบ) และเพิ่มภาษาอื่นนอกจากไทย/อังกฤษ


## สร้างไฟล์ APK สำหรับแจก

1. สร้าง keystore (ครั้งเดียว เก็บสำรองไว้ 2 ที่ และห้าม commit):
   `keytool -genkey -v -keystore D:\keys\introverter-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias introverter`
2. คัดลอก `android/key.properties.example` เป็น `android/key.properties` แล้วกรอกรหัสผ่าน/พาธ
3. เพิ่มแอป Android `com.mbenzb.introverter` ใน Firebase พร้อม SHA-1/SHA-256 ของ debug และ release key แล้วโหลด `google-services.json` ใหม่ + รัน `flutterfire configure`
4. `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`
