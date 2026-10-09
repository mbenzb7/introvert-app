import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/theme_controller.dart';
import 'auth_service.dart';
import 'profile_photo_service.dart';

enum SyncState { idle, syncing, ok, error }

class SyncStatus {
  const SyncStatus(this.state, {this.lastAt, this.message});
  final SyncState state;
  final DateTime? lastAt;
  final String? message;
}

/// ซิงค์ข้อมูลในเครื่อง (shared_preferences) กับ Firestore ของบัญชีที่ล็อกอิน
///
/// แนวคิด: เก็บ "ค่าตอนซิงค์ครั้งล่าสุด" (base) ไว้ แล้วทำ 3-way merge ต่อ 1 key
/// - คะแนน/ตัวนับ: รวมส่วนต่างจากทั้งสองเครื่อง
/// - รายการ/ประวัติ: รวมกัน (บันทึกประจำวันรองรับการแก้และลบข้ามเครื่อง)
/// - ค่าตั้งค่า: ฝั่งที่เปลี่ยนล่าสุดชนะ
/// เก็บที่ users/{uid}/sync/main และ users/{uid}/sync/journal
class SyncService {
  SyncService._();
  static final SyncService instance = SyncService._();

  static const _kBase = 'sync_base';
  static const _kUid = 'sync_uid';
  static const _kLastAt = 'sync_last_at';

  final ValueNotifier<SyncStatus> status =
      ValueNotifier(const SyncStatus(SyncState.idle));

  StreamSubscription<User?>? _authSub;
  bool _running = false;
  DateTime? _lastAttempt;

  // ---------- ชนิดการรวมข้อมูลของแต่ละ key ----------
  static const _sumKeys = ['checkin_points', 'fake_call_total_count'];
  static const _maxKeys = [
    'checkin_longest_streak',
    'badges_best_introvert',
    'badges_best_journal',
    'personality_quiz_count',
  ];
  static const _setKeys = [
    'articles_read_ids',
    'theme_unlocked_v2',
    'social_energy_good_days',
  ];
  static const _mapMaxKeys = ['social_energy_history', 'panic_usage_history'];
  static const _mapEarliestKeys = ['badges_unlocked'];
  static const _checkInGroup = [
    'checkin_streak',
    'checkin_last_date',
    'checkin_history',
  ];
  static const _energyGroup = [
    'social_energy_date',
    'social_energy_percent',
    'social_energy_interaction_count',
  ];
  static const _quizKey = 'personality_quiz_result';
  static const _threeWayKeys = [
    'social_energy_setting_drop',
    'social_energy_setting_first_rest',
    'social_energy_setting_extra_rest',
    'social_energy_setting_max_rest',
    'fake_call_caller_name',
    'fake_call_time_mode',
    'fake_call_custom_amount',
    'fake_call_custom_unit',
    'theme_mode',
    'theme_id',
    ProfilePhotoService.kB64,
  ];
  static const _journalKey = 'journal_entries';
  static const _doubleKeys = {'social_energy_percent', 'social_energy_setting_drop'};

  List<String> get _mainKeys => [
        ..._sumKeys,
        ..._maxKeys,
        ..._setKeys,
        ..._mapMaxKeys,
        ..._mapEarliestKeys,
        ..._checkInGroup,
        ..._energyGroup,
        _quizKey,
        ..._threeWayKeys,
      ];

  // ---------- เริ่มทำงาน ----------

  /// เรียกครั้งเดียวตอนเริ่มแอป (หลัง Firebase พร้อม): ซิงค์อัตโนมัติเมื่อล็อกอิน
  void start() {
    _authSub?.cancel();
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) syncNow();
    });
  }

  /// ใช้ตอนแอปกลับมา/ออกจากหน้าจอ: ข้ามถ้าเพิ่งซิงค์ไปไม่นาน
  Future<void> syncIfDue() async {
    final last = _lastAttempt;
    if (last != null && DateTime.now().difference(last).inSeconds < 30) return;
    await syncNow();
  }

  Future<DateTime?> getLastSyncAt() async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_kLastAt);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  // ---------- ซิงค์ ----------

  /// ซิงค์ให้เสร็จก่อนทำอะไรที่ทำให้ข้อมูลในเครื่องถูกล้าง (เช่น ออกจากระบบ/สลับบัญชี)
  /// ถ้ากำลังซิงค์อยู่จะรอให้จบก่อน แล้วซิงค์อีกรอบเพื่อให้ได้ข้อมูลล่าสุด
  Future<void> flush() async {
    for (var i = 0; i < 100 && _running; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await syncNow();
  }

  Future<void> syncNow() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _running) return;
    if (!user.emailVerified) {
      // อาจเพิ่งกดลิงก์ยืนยันมา: ตรวจสถานะล่าสุดจากเซิร์ฟเวอร์ก่อน
      final verified = await AuthService.instance.refreshVerified();
      if (!verified) {
        // ยังไม่ยืนยันอีเมล: ไม่ซิงค์ (ข้อมูลยังเก็บในเครื่องตามปกติ)
        status.value = SyncStatus(SyncState.idle, lastAt: status.value.lastAt);
        return;
      }
    }
    _running = true;
    _lastAttempt = DateTime.now();
    final prev = status.value;
    status.value = SyncStatus(SyncState.syncing, lastAt: prev.lastAt);
    try {
      await _doSync(user.uid).timeout(const Duration(seconds: 25));
      final at = DateTime.now();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kLastAt, at.millisecondsSinceEpoch);
      status.value = SyncStatus(SyncState.ok, lastAt: at);
    } on TimeoutException {
      status.value = SyncStatus(SyncState.error,
          lastAt: prev.lastAt, message: 'เชื่อมต่อช้าเกินไป ลองใหม่อีกครั้ง');
    } on FirebaseException catch (e) {
      final denied = e.code == 'permission-denied';
      status.value = SyncStatus(
        SyncState.error,
        lastAt: prev.lastAt,
        message: denied
            ? 'ไม่มีสิทธิ์เขียนข้อมูล (ตรวจ Firestore Rules ใน Firebase Console)'
            : 'ซิงค์ไม่สำเร็จ (${e.code})',
      );
    } catch (e) {
      status.value = SyncStatus(SyncState.error,
          lastAt: prev.lastAt, message: 'ซิงค์ไม่สำเร็จ ลองใหม่อีกครั้ง');
    } finally {
      _running = false;
    }
  }

  Future<void> _doSync(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final before = '${prefs.getString('theme_id')}|${prefs.getString('theme_mode')}';
    final photoBefore = prefs.getString(ProfilePhotoService.kB64);

    // เปลี่ยนบัญชีบนเครื่องเดิม: ข้อมูลในเครื่องเป็นของบัญชีก่อนหน้า (ซิงค์เก็บไว้ใน cloud แล้ว) → ล้างก่อนดึง
    final savedUid = prefs.getString(_kUid);
    Map<String, dynamic> base = {};
    if (savedUid != null && savedUid != uid) {
      for (final k in [..._mainKeys, _journalKey]) {
        await prefs.remove(k);
      }
      await prefs.remove(_kBase);
      await ProfilePhotoService.instance.resetLocal();
    } else {
      base = _decodeMap(prefs.getString(_kBase));
    }

    final col = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('sync');
    final mainRef = col.doc('main');
    final journalRef = col.doc('journal');

    const serverOnly = GetOptions(source: Source.server);
    final snaps = await Future.wait([mainRef.get(serverOnly), journalRef.get(serverOnly)]);
    final cloudMain = _normalizeCloud(snaps[0].data()?['data']);
    final cloudJournal = _normalizeCloud(snaps[1].data()?['data']);

    final newBase = <String, dynamic>{};

    // ---- main ----
    final mergedMain = _mergeMain(prefs, cloudMain, base);
    var mainDirty = false;
    for (final k in _mainKeys) {
      final merged = mergedMain[k];
      await _writeLocal(prefs, k, merged);
      if (!_eq(merged, cloudMain[k])) mainDirty = true;
      if (merged != null) newBase[k] = merged;
    }
    if (mainDirty || !snaps[0].exists) {
      await mainRef.set({
        'data': {for (final e in mergedMain.entries) if (e.value != null) e.key: e.value},
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    // ---- journal ----
    final localJ = _decodeStringMap(prefs.getString(_journalKey));
    final cloudJ = _decodeStringMap(cloudJournal[_journalKey] as String?);
    final baseJ = _decodeStringMap(base[_journalKey] as String?);
    final mergedJ = _threeWayMap(localJ, cloudJ, baseJ);
    final mergedJStr = mergedJ.isEmpty ? null : _encodeSorted(mergedJ);
    await _writeLocal(prefs, _journalKey, mergedJStr);
    if (!_eq(mergedJStr, cloudJournal[_journalKey]) || !snaps[1].exists) {
      await journalRef.set({
        'data': {if (mergedJStr != null) _journalKey: mergedJStr},
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    if (mergedJStr != null) newBase[_journalKey] = mergedJStr;

    await prefs.setString(_kBase, jsonEncode(newBase));
    await prefs.setString(_kUid, uid);

    // ธีมอาจถูกอัปเดตจากเครื่องอื่น → โหลดใหม่ถ้าเปลี่ยน
    final after = '${prefs.getString('theme_id')}|${prefs.getString('theme_mode')}';
    if (before != after) await ThemeController.instance.reload();

    // รูปโปรไฟล์อาจถูกเปลี่ยน/ลบจากเครื่องอื่น → แจ้งหน้าโปรไฟล์ให้โหลดใหม่
    if (photoBefore != prefs.getString(ProfilePhotoService.kB64)) {
      ProfilePhotoService.instance.changed.value++;
    }
  }

  // ---------- รวมข้อมูล ----------

  Map<String, dynamic> _mergeMain(
      SharedPreferences prefs, Map<String, dynamic> cloud, Map<String, dynamic> base) {
    final out = <String, dynamic>{};
    dynamic local(String k) => _readLocal(prefs, k);

    for (final k in _sumKeys) {
      final l = local(k) as int?;
      final c = cloud[k] as int?;
      final b = base[k] as int?;
      if (l == null && c == null) continue;
      final m = (c ?? 0) + ((l ?? 0) - (b ?? 0));
      out[k] = m < 0 ? 0 : m;
    }
    for (final k in _maxKeys) {
      final l = local(k) as int?;
      final c = cloud[k] as int?;
      if (l == null && c == null) continue;
      out[k] = (l ?? 0) > (c ?? 0) ? l : c;
    }
    for (final k in _setKeys) {
      final l = (local(k) as List<String>?) ?? const <String>[];
      final c = (cloud[k] as List<String>?) ?? const <String>[];
      final u = {...l, ...c}.toList()..sort();
      if (u.isNotEmpty) out[k] = u;
    }
    for (final k in _mapMaxKeys) {
      final l = _decodeIntMap(local(k) as String?);
      final c = _decodeIntMap(cloud[k] as String?);
      final m = <String, int>{...c};
      l.forEach((d, v) {
        if (v > (m[d] ?? -1)) m[d] = v;
      });
      if (m.isNotEmpty) out[k] = _encodeSorted(m);
    }
    for (final k in _mapEarliestKeys) {
      final l = _decodeStringMap(local(k) as String?);
      final c = _decodeStringMap(cloud[k] as String?);
      final m = <String, String>{...c};
      l.forEach((id, d) {
        final other = m[id];
        if (other == null || d.compareTo(other) < 0) m[id] = d;
      });
      if (m.isNotEmpty) out[k] = _encodeSorted(m);
    }

    // เช็คอิน: streak/วันล่าสุดตามฝั่งที่เช็คอินล่าสุด, ประวัติรวมกัน
    {
      final lLast = local('checkin_last_date') as String?;
      final cLast = cloud['checkin_last_date'] as String?;
      final lStreak = local('checkin_streak') as int?;
      final cStreak = cloud['checkin_streak'] as int?;
      String? last;
      int? streak;
      if (lLast == null && cLast == null) {
        streak = (lStreak ?? 0) > (cStreak ?? 0) ? lStreak : cStreak;
      } else if (cLast == null || (lLast != null && lLast.compareTo(cLast) > 0)) {
        last = lLast;
        streak = lStreak;
      } else if (lLast == null || cLast.compareTo(lLast) > 0) {
        last = cLast;
        streak = cStreak;
      } else {
        last = lLast;
        streak = (lStreak ?? 0) > (cStreak ?? 0) ? lStreak : cStreak;
      }
      if (last != null) out['checkin_last_date'] = last;
      if (streak != null) out['checkin_streak'] = streak;
      final hl = _decodeList(local('checkin_history') as String?);
      final hc = _decodeList(cloud['checkin_history'] as String?);
      final h = {...hl, ...hc}.toList()..sort();
      if (h.isNotEmpty) {
        final trimmed = h.length > 60 ? h.sublist(h.length - 60) : h;
        out['checkin_history'] = jsonEncode(trimmed);
      }
    }

    // พลังงานของวันนี้: ฝั่งที่เป็นวันใหม่กว่าชนะ ถ้าวันเดียวกันเอาฝั่งที่เหนื่อยกว่า
    {
      final lDate = local('social_energy_date') as String?;
      final cDate = cloud['social_energy_date'] as String?;
      final lP = local('social_energy_percent') as double?;
      final cP = cloud['social_energy_percent'] as double?;
      final lC = local('social_energy_interaction_count') as int?;
      final cC = cloud['social_energy_interaction_count'] as int?;
      String? date;
      double? percent;
      int? count;
      if (lDate == null && cDate == null) {
        // ไม่มีข้อมูล
      } else if (cDate == null || (lDate != null && lDate.compareTo(cDate) > 0)) {
        date = lDate;
        percent = lP;
        count = lC;
      } else if (lDate == null || cDate.compareTo(lDate) > 0) {
        date = cDate;
        percent = cP;
        count = cC;
      } else {
        date = lDate;
        percent = (lP != null && cP != null) ? (lP < cP ? lP : cP) : (lP ?? cP);
        count = (lC ?? 0) > (cC ?? 0) ? lC : cC;
      }
      if (date != null) out['social_energy_date'] = date;
      if (percent != null) out['social_energy_percent'] = percent;
      if (count != null) out['social_energy_interaction_count'] = count;
    }

    // ผลแบบทดสอบ: อันที่ทำล่าสุดชนะ
    {
      final l = _decodeAnyMap(local(_quizKey) as String?);
      final c = _decodeAnyMap(cloud[_quizKey] as String?);
      Map<String, dynamic>? pick;
      if (l.isEmpty) {
        pick = c.isEmpty ? null : c;
      } else if (c.isEmpty) {
        pick = l;
      } else {
        final lt = (l['takenAt'] ?? '').toString();
        final ct = (c['takenAt'] ?? '').toString();
        pick = ct.compareTo(lt) > 0 ? c : l;
      }
      if (pick != null) out[_quizKey] = jsonEncode(pick);
    }

    // ค่าตั้งค่า: 3-way (ฝั่งที่เปลี่ยนจากครั้งก่อนชนะ)
    for (final k in _threeWayKeys) {
      final l = local(k);
      final c = cloud[k];
      final b = base[k];
      dynamic m;
      if (_eq(l, b)) {
        m = c;
      } else if (_eq(c, b)) {
        m = l;
      } else {
        m = l;
      }
      if (m != null) out[k] = m;
    }
    return out;
  }

  Map<String, String> _threeWayMap(
      Map<String, String> l, Map<String, String> c, Map<String, String> b) {
    final out = <String, String>{};
    for (final k in {...l.keys, ...c.keys}) {
      final lv = l[k], cv = c[k], bv = b[k];
      String? m;
      if (lv == cv) {
        m = lv;
      } else if (lv == bv) {
        m = cv; // ในเครื่องไม่ได้แก้ → ตาม cloud (รวมกรณีถูกลบจากเครื่องอื่น)
      } else if (cv == bv) {
        m = lv; // cloud ไม่ได้แก้ → ตามในเครื่อง (รวมกรณีลบในเครื่อง)
      } else {
        m = lv ?? cv; // แก้ทั้งคู่ → ใช้ในเครื่อง
      }
      if (m != null) out[k] = m;
    }
    return out;
  }

  // ---------- ตัวช่วย ----------

  dynamic _readLocal(SharedPreferences prefs, String key) {
    final v = prefs.get(key);
    if (v == null) return null;
    if (v is List) return v.map((e) => e.toString()).toList();
    if (_doubleKeys.contains(key) && v is num) return v.toDouble();
    return v;
  }

  Future<void> _writeLocal(SharedPreferences prefs, String key, dynamic v) async {
    if (v == null) {
      if (prefs.containsKey(key)) await prefs.remove(key);
      return;
    }
    if (_eq(prefs.get(key), v)) return;
    if (v is int) {
      await prefs.setInt(key, v);
    } else if (v is double) {
      await prefs.setDouble(key, v);
    } else if (v is bool) {
      await prefs.setBool(key, v);
    } else if (v is String) {
      await prefs.setString(key, v);
    } else if (v is List) {
      await prefs.setStringList(key, v.map((e) => e.toString()).toList());
    }
  }

  Map<String, dynamic> _normalizeCloud(dynamic raw) {
    final out = <String, dynamic>{};
    if (raw is! Map) return out;
    raw.forEach((k, v) {
      final key = k.toString();
      if (v is List) {
        out[key] = v.map((e) => e.toString()).toList();
      } else if (v is num) {
        out[key] = _doubleKeys.contains(key) ? v.toDouble() : (v is double && v == v.roundToDouble() ? v.toInt() : v);
      } else {
        out[key] = v;
      }
    });
    return out;
  }

  bool _eq(dynamic a, dynamic b) {
    if (a is num && b is num) return a == b;
    return jsonEncode(a) == jsonEncode(b);
  }

  Map<String, dynamic> _decodeMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  Map<String, dynamic> _decodeAnyMap(String? raw) => _decodeMap(raw);

  Map<String, String> _decodeStringMap(String? raw) =>
      _decodeMap(raw).map((k, v) => MapEntry(k, v.toString()));

  Map<String, int> _decodeIntMap(String? raw) =>
      _decodeMap(raw).map((k, v) => MapEntry(k, (v as num).toInt()));

  List<String> _decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List).map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  String _encodeSorted(Map<String, dynamic> m) {
    final keys = m.keys.toList()..sort();
    return jsonEncode({for (final k in keys) k: m[k]});
  }
}
