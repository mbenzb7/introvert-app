import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// จัดการรูปโปรไฟล์ที่ผู้ใช้เลือกเอง เก็บเป็นไฟล์ในเครื่อง (ยังไม่ผูกกับบัญชี/ไม่ขึ้นเซิร์ฟเวอร์)
class ProfilePhotoService {
  ProfilePhotoService._();
  static final ProfilePhotoService instance = ProfilePhotoService._();

  static const _key = 'profile_photo_path';
  final ImagePicker _picker = ImagePicker();

  /// path ของรูปปัจจุบัน (null ถ้ายังไม่เคยตั้ง หรือไฟล์หายไปแล้ว)
  Future<String?> getPath() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_key);
    if (path == null) return null;
    return File(path).existsSync() ? path : null;
  }

  /// เลือกรูปจากแกลเลอรีหรือกล้อง แล้วคัดลอกเก็บไว้ถาวร
  /// คืน path ใหม่ หรือ null ถ้าผู้ใช้ยกเลิก
  Future<String?> pick(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    // ตั้งชื่อใหม่ทุกครั้ง เพื่อไม่ให้ Flutter ใช้รูปเก่าที่แคชไว้
    final newPath =
        '${dir.path}/profile_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy(newPath);

    await _deleteOld();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, newPath);
    return newPath;
  }

  Future<void> clear() async {
    await _deleteOld();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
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
