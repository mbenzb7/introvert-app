import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ค่าตั้งของโทรปลอมที่ผู้ใช้ปรับ (ชื่อผู้โทร, โหมดเวลา, จำนวน, หน่วย) เก็บในเครื่อง
class FakeCallSettings {
  final String callerName;
  final String timeMode; // 'ทันที' หรือ 'กำหนดเอง'
  final String customAmount;
  final String customUnit; // 'วินาที' หรือ 'นาที'

  const FakeCallSettings({
    required this.callerName,
    required this.timeMode,
    required this.customAmount,
    required this.customUnit,
  });

  static const defaults = FakeCallSettings(
    callerName: 'แม่',
    timeMode: 'ทันที',
    customAmount: '15',
    customUnit: 'วินาที',
  );
}

class FakeCallSettingsService {
  FakeCallSettingsService._();
  static final FakeCallSettingsService instance = FakeCallSettingsService._();

  static const _kName = 'fake_call_caller_name';
  static const _kMode = 'fake_call_time_mode';
  static const _kAmount = 'fake_call_custom_amount';
  static const _kUnit = 'fake_call_custom_unit';

  Future<FakeCallSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    const d = FakeCallSettings.defaults;
    final mode = prefs.getString(_kMode) ?? d.timeMode;
    final unit = prefs.getString(_kUnit) ?? d.customUnit;
    return FakeCallSettings(
      callerName: prefs.getString(_kName) ?? d.callerName,
      timeMode: (mode == 'ทันที' || mode == 'กำหนดเอง') ? mode : d.timeMode,
      customAmount: prefs.getString(_kAmount) ?? d.customAmount,
      customUnit: (unit == 'วินาที' || unit == 'นาที') ? unit : d.customUnit,
    );
  }

  Future<void> save(FakeCallSettings s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName, s.callerName);
    await prefs.setString(_kMode, s.timeMode);
    await prefs.setString(_kAmount, s.customAmount);
    await prefs.setString(_kUnit, s.customUnit);
    // ให้วิดเจ็ตหน้าจอหลักแสดงค่าล่าสุด
    try {
      await const MethodChannel('introverter/system').invokeMethod('updateWidget');
    } catch (_) {}
  }
}
