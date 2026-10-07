# Introvert App — Starter Project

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

## ฟีเจอร์ที่ทำงานได้จริงแล้ว

- **โทรปลอมทันที (Fake Call)**: ตั้งชื่อผู้โทรและเวลาก่อนสายเข้าได้ผ่านไอคอน
  ฟันเฟืองที่มุมขวาของการ์ด (เลือก "ทันที" หรือ "กำหนดเอง" + ใส่จำนวนวินาที/นาทีเอง)
  ใช้ `flutter_local_notifications` ตั้งแจ้งเตือนแบบ full-screen intent
- **Social Energy Tracker**: ตอนนี้ใช้ข้อมูลจริงแล้ว ไม่ได้ hardcode อีกต่อไป
  - เก็บข้อมูลด้วย `shared_preferences` (เครื่องของผู้ใช้เอง ไม่ต้องมี backend)
  - กดปุ่ม "บันทึกว่าเพิ่งเข้าสังคมมา" ทุกครั้งที่ไปเข้าสังคม → พลังงานจะลดลงทีละ ~12%
    และตัวนับ "ครั้งที่เข้าสังคมวันนี้" จะเพิ่มขึ้น
  - "เวลาพักที่แนะนำ" คำนวณจากจำนวนครั้งที่เข้าสังคมวันนี้ (5 นาทีต่อครั้งแรก
    เพิ่มทีละ 5 นาที สูงสุด 45 นาที)
  - ข้อมูลรีเซ็ตเป็นพลังงานเต็ม (100%) อัตโนมัติทุกวันใหม่ (เทียบวันที่ปัจจุบัน)
  - โค้ดหลักอยู่ที่ `lib/services/social_energy_service.dart`

## จุดที่ยังต้องต่อยอด

- ปุ่ม "ปุ่มฉุกเฉิน" และ "หาเรื่องคุย" ใน `_buildToolGrid()` ยังเป็น UI เปล่าๆ
  ยังไม่ผูก logic จริง
- การ์ดบันทึกประจำวัน (`_buildJournalCard()`) ยังเป็น placeholder
  ยังเขียน/บันทึกจริงไม่ได้ — แนะนำให้ใช้ `shared_preferences` แบบเดียวกับ
  Social Energy Tracker หรือ `sqflite` ถ้าอยากเก็บประวัติหลายวัน
- เสียงเรียกเข้ายังใช้เสียงแจ้งเตือนมาตรฐานของระบบ ยังไม่ได้ทำเสียงโทรศัพท์จริง
- `AndroidScheduleMode.alarmClock` ถูกใช้เพื่อความแน่นอนของการแจ้งเตือน
  (ผู้ใช้จะเห็นไอคอนนาฬิกาปลุกเล็กๆ ที่สถานะบาร์ ซึ่งเป็นพฤติกรรมปกติของโหมดนี้)
- ยังไม่เชื่อม Firebase (วางแผนไว้สำหรับ sync ข้ามอุปกรณ์ในอนาคต)
