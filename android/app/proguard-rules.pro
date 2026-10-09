# flutter_local_notifications ใช้ Gson อ่านข้อมูลแจ้งเตือนที่ตั้งเวลาไว้ ต้องไม่ให้ R8 ตัด generic signature
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.dexterous.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
