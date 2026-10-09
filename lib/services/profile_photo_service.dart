import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// จัดการรูปโปรไฟล์ที่ผู้ใช้เลือกเอง
///
/// เก็บ 2 ที่: ไฟล์ในเครื่อง (ใช้แสดงผล) และสำเนาเล็กๆ แบบ base64 ใน shared_preferences
/// (key [kB64]) ซึ่ง SyncService ซิงค์ขึ้นบัญชีให้ จึงเห็นรูปเดียวกันทุกเครื่องที่ล็อกอิน
/// รูปถูกย่อเหลือไม่เกิน 320px จึงมีขนาดหลักสิบ KB อยู่ใน Firestore แผนฟรีได้ (ไม่ใช้ Storage)
class ProfilePhotoService {
  ProfilePhotoService._();
  static final ProfilePhotoService instance = ProfilePhotoService._();

  /// ค่า base64 ของรูป — ซิงค์ข้ามเครื่อง
  static const kB64 = 'profile_photo_b64';

  static const _key = 'profile_photo_path';
  static const _kMigrated = 'profile_photo_migrated';
  static const _kLocalOnly = 'profile_photo_local_only';

  /// รูปเก่า (ก่อนมีซิงค์) ที่ใหญ่เกินนี้จะไม่ถูกอัปโหลด เพื่อไม่ให้เอกสาร Firestore ใกล้เพดาน 1MB
  static const _maxSyncBytes = 450 * 1024;

  final ImagePicker _picker = ImagePicker();

  /// เพิ่มค่าเมื่อรูปเปลี่ยนจากการซิงค์ (หน้าโปรไฟล์ฟังเพื่อโหลดรูปใหม่)
  final ValueNotifier<int> changed = ValueNotifier(0);

  /// path ของรูปปัจจุบัน (null ถ้ายังไม่เคยตั้ง หรือถูกลบแล้ว)
  Future<String?> getPath() async {
    final prefs = await SharedPreferences.getInstance();
    var b64 = prefs.getString(kB64);
    final path = prefs.getString(_key);
    final file = path == null ? null : File(path);
    final fileOk = file != null && file.existsSync();

    // รูปที่ตั้งไว้ก่อนมีระบบซิงค์: สร้างสำเนา base64 ให้ครั้งเดียว
    if (!(prefs.getBool(_kMigrated) ?? false)) {
      await prefs.setBool(_kMigrated, true);
      if (b64 == null && fileOk) {
        final bytes = await file!.readAsBytes();
        if (bytes.length <= _maxSyncBytes) {
          b64 = base64Encode(bytes);
          await prefs.setString(kB64, b64);
        } else {
          await prefs.setBool(_kLocalOnly, true);
        }
      }
    }

    if (b64 == null) {
      if (fileOk && (prefs.getBool(_kLocalOnly) ?? false)) return path;
      // ไม่มีรูปในบัญชีแล้ว (เช่น ลบจากอีกเครื่อง/สลับบัญชี): เก็บกวาดไฟล์ในเครื่อง
      if (path != null) {
        await prefs.remove(_key);
        try {
          if (file!.existsSync()) await file.delete();
        } catch (_) {}
      }
      return null;
    }

    // มีรูปจากบัญชี: ถ้าไฟล์ในเครื่องไม่ตรง (หรือยังไม่มี) ให้สร้างใหม่จาก base64
    if (fileOk && base64Encode(await file!.readAsBytes()) == b64) return path;
    final newPath = await _writeFile(base64Decode(b64));
    if (path != null) {
      try {
        final old = File(path);
        if (old.existsSync()) await old.delete();
      } catch (_) {}
    }
    await prefs.setString(_key, newPath);
    return newPath;
  }

  Future<String> _writeFile(List<int> bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    // ตั้งชื่อใหม่ทุกครั้ง เพื่อไม่ให้ Flutter ใช้รูปเก่าที่แคชไว้
    final newPath =
        '${dir.path}/profile_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(newPath).writeAsBytes(bytes, flush: true);
    return newPath;
  }

  /// เลือกรูปจากแกลเลอรีหรือกล้อง ย่อแล้วเก็บถาวร
  /// คืน path ใหม่ หรือ null ถ้าผู้ใช้ยกเลิก
  Future<String?> pick(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 320,
      maxHeight: 320,
      imageQuality: 75,
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    final newPath = await _writeFile(bytes);

    await _deleteOld();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, newPath);
    await prefs.setString(kB64, base64Encode(bytes));
    await prefs.setBool(_kMigrated, true);
    await prefs.remove(_kLocalOnly);
    return newPath;
  }

  /// ล้างรูปในเครื่องทั้งหมดเมื่อสลับไปบัญชีอื่น (รูปของบัญชีใหม่จะถูกดึงจากคลาวด์ตอนซิงค์)
  Future<void> resetLocal() async {
    await _deleteOld();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    await prefs.remove(kB64);
    await prefs.remove(_kLocalOnly);
    await prefs.setBool(_kMigrated, true);
  }

  Future<void> clear() async {
    await _deleteOld();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    await prefs.remove(kB64);
    await prefs.remove(_kLocalOnly);
    await prefs.setBool(_kMigrated, true);
  }

  Future<void> _deleteOld() async {
    final prefs = await SharedPreferences.getInstance();
    final old = prefs.getString(_key);
    if (old == null) return;
    try {
      final f = File(old);
      if (f.existsSync()) await f.delete();
    } catch (_) {}
  }
}
