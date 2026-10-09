import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';

/// สีหน้าจอโทรเข้าแบบโทรศัพท์ทั่วไป ไม่เปลี่ยนตามธีมของแอป
const _kCallBg = Color(0xFF202124);
const _kCallAvatar = Color(0xFF5F6368);
const _kCallText = Colors.white;
const _kCallTextMuted = Color(0xFFBDC1C6);
const _kCallDecline = Color(0xFFEA4335);
const _kCallAccept = Color(0xFF34A853);

/// หน้าจอ "สายเรียกเข้า" ปลอม แสดงเต็มจอเมื่อผู้ใช้แตะการแจ้งเตือน
class FakeCallScreen extends StatelessWidget {
  final String callerName;

  const FakeCallScreen({super.key, required this.callerName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kCallBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
          child: Column(
            children: [
              const Spacer(flex: 2),
              CircleAvatar(
                radius: 56,
                backgroundColor: _kCallAvatar,
                child: Text(
                  callerName.isNotEmpty ? callerName[0] : '?',
                  style: TextStyle(
                    fontSize: 42,
                    color: _kCallText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                callerName,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: _kCallText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'กำลังโทรเข้า...',
                style: TextStyle(
                  fontSize: 15,
                  color: _kCallTextMuted,
                ),
              ),
              const Spacer(flex: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CallButton(
                    icon: Icons.call_end_rounded,
                    color: _kCallDecline,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  _CallButton(
                    icon: Icons.call_rounded,
                    color: _kCallAccept,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CallButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}
