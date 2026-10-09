import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:vibration/vibration.dart';

import '../l10n/app_lang.dart';
import '../services/fake_call_service.dart';

/// สีหน้าจอโทรเข้าแบบโทรศัพท์ทั่วไป ไม่เปลี่ยนตามธีมของแอป
const _kCallBg = Color(0xFF202124);
const _kCallText = Colors.white;
const _kCallTextMuted = Color(0xFFBDC1C6);
const _kCallDecline = Color(0xFFDB3B34);
const _kCallAccept = Color(0xFF16A864);
const _kCallKey = Color(0xFF3C4043); // ปุ่มสี่เหลี่ยมมนในหน้าคุย

/// หน้าจอ "สายเรียกเข้า" ปลอม แสดงเต็มจอเมื่อผู้ใช้แตะการแจ้งเตือน
///
/// ระหว่างรอรับสายจะเล่นเสียงเรียกเข้าของเครื่องวนซ้ำและสั่นไม่หยุด
/// จนกว่าจะกดรับ/วางสาย (หรือครบ [_ringTimeout] เหมือนสายที่ไม่มีคนรับ)
/// เมื่อกดรับสายจะขึ้นตัวนับเวลาเหมือนคุยจริง
class FakeCallScreen extends StatefulWidget {
  final String callerName;

  const FakeCallScreen({super.key, required this.callerName});

  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen> {
  static const _ringTimeout = Duration(minutes: 2);

  bool _answered = false;
  bool _muted = false;
  bool _speaker = false;
  bool _recording = false;
  Duration _elapsed = Duration.zero;
  Timer? _callTimer;
  Timer? _ringTimeoutTimer;

  @override
  void initState() {
    super.initState();
    FakeCallService.instance.cancelFakeCall();
    _startRinging();
    _ringTimeoutTimer = Timer(_ringTimeout, () {
      if (!_answered && mounted) Navigator.of(context).maybePop();
    });
  }

  Future<void> _startRinging() async {
    try {
      await FlutterRingtonePlayer().play(
        android: AndroidSounds.ringtone,
        ios: IosSounds.electronic,
        looping: true,
        volume: 1.0,
        asAlarm: false,
      );
    } catch (_) {}
    try {
      if (await Vibration.hasVibrator() ?? false) {
        // สั่น 1 วินาที เว้น 1 วินาที วนซ้ำ (repeat: 0 = เริ่มวนจากตำแหน่งแรก)
        Vibration.vibrate(pattern: [0, 1000, 1000], repeat: 0);
      }
    } catch (_) {}
  }

  Future<void> _stopRinging() async {
    try {
      await FlutterRingtonePlayer().stop();
    } catch (_) {}
    try {
      await Vibration.cancel();
    } catch (_) {}
  }

  void _answer() {
    if (_answered) return;
    _ringTimeoutTimer?.cancel();
    _stopRinging();
    setState(() => _answered = true);
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  void _hangUp() => Navigator.of(context).maybePop();

  @override
  void dispose() {
    _ringTimeoutTimer?.cancel();
    _callTimer?.cancel();
    _stopRinging();
    FakeCallService.instance.endCallMode();
    super.dispose();
  }

  String get _timerText {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = _elapsed.inHours;
    final m = _elapsed.inMinutes.remainder(60);
    final s = _elapsed.inSeconds.remainder(60);
    return h > 0 ? '${two(h)}:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            _background(),
            SafeArea(child: _answered ? _inCall() : _incoming()),
          ],
        ),
      ),
    );
  }

  /// พื้นหลังสีเทาเข้มเรียบๆ เหมือนเดิม (ไม่ไล่สี ไม่มีแสงนวล)
  Widget _background() => const ColoredBox(color: _kCallBg);

  Widget _identity({required String subtitle}) {
    final name = widget.callerName;
    return Column(
      children: [
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 38,
            height: 1.15,
            fontWeight: FontWeight.w700,
            color: _kCallText,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 19, color: _kCallText),
        ),
        const SizedBox(height: 28),
        CircleAvatar(
          radius: 50,
          backgroundColor: const Color(0xFF5F6368),
          child: Text(
            name.isNotEmpty ? String.fromCharCodes(name.runes.take(1)) : '?',
            style: const TextStyle(
              fontSize: 44,
              color: _kCallText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- สายเรียกเข้า ----------------
  Widget _incoming() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Column(
        children: [
          const SizedBox(height: 56),
          Text(
            'สายเรียกเข้า',
            style: TextStyle(fontSize: 19, color: _kCallText),
          ),
          const SizedBox(height: 48),
          _identity(subtitle: 'มือถือ'),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _RingButton(
                icon: Icons.call_rounded,
                color: _kCallAccept,
                onTap: _answer,
              ),
              _RingButton(
                icon: Icons.call_end_rounded,
                color: _kCallDecline,
                onTap: _hangUp,
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            'ส่งข้อความ',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: _kCallText,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: 120,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.85),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }

  // ---------------- ระหว่างคุยสาย ----------------
  Widget _inCall() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          const SizedBox(height: 34),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.call_rounded, color: _kCallText, size: 22),
              const SizedBox(width: 10),
              Text(
                _timerText,
                style: TextStyle(
                  fontSize: 22,
                  color: _kCallText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 36),
          _identity(subtitle: 'มือถือ'),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _KeyButton(
                icon: Icons.voicemail_rounded,
                label: 'บันทึกเสียง',
                active: _recording,
                onTap: () => setState(() => _recording = !_recording),
              ),
              _KeyButton(
                icon: _muted ? Icons.mic_off_rounded : Icons.mic_none_rounded,
                label: 'ปิดไมค์',
                active: _muted,
                onTap: () => setState(() => _muted = !_muted),
              ),
              _KeyButton(
                icon: Icons.bluetooth_rounded,
                label: 'บลูทูธ',
                active: false,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 26),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _KeyButton(
                icon: Icons.volume_up_outlined,
                label: 'ลำโพง',
                active: _speaker,
                onTap: () => setState(() => _speaker = !_speaker),
              ),
              _KeyButton(
                icon: Icons.dialpad_rounded,
                label: 'แป้นพิมพ์',
                active: false,
                onTap: () {},
              ),
              _KeyButton(
                icon: Icons.more_vert_rounded,
                label: 'เพิ่มเติม',
                active: false,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 28),
          _CallButton(
            icon: Icons.call_end_rounded,
            color: _kCallDecline,
            onTap: _hangUp,
            size: 76,
          ),
          const SizedBox(height: 22),
        ],
      ),
    );
  }
}

/// ปุ่มรับ/วางสายแบบมีวงแหวนโปร่งใสล้อมรอบ (หน้าสายเข้า)
class _RingButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _RingButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 88,
        height: 88,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Color(0x40FFFFFF),
          shape: BoxShape.circle,
        ),
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 34),
        ),
      ),
    );
  }
}

/// ปุ่มสี่เหลี่ยมมนพร้อมป้ายชื่อ (หน้าระหว่างคุย)
class _KeyButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _KeyButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 96,
        child: Column(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: active ? Colors.white : _kCallKey,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Icon(
                icon,
                size: 34,
                color: active ? _kCallBg : _kCallText,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: _kCallText),
            ),
          ],
        ),
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final double size;

  const _CallButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: size * .45),
      ),
    );
  }
}
