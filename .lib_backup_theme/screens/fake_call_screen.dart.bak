import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// หน้าจอ "สายเรียกเข้า" ปลอม แสดงเต็มจอเมื่อผู้ใช้แตะการแจ้งเตือน
class FakeCallScreen extends StatelessWidget {
  final String callerName;

  const FakeCallScreen({super.key, required this.callerName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
          child: Column(
            children: [
              const Spacer(flex: 2),
              CircleAvatar(
                radius: 56,
                backgroundColor: AppColors.inkDeep2,
                child: Text(
                  callerName.isNotEmpty ? callerName[0] : '?',
                  style: const TextStyle(
                    fontSize: 42,
                    color: AppColors.textOnDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                callerName,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textOnDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'กำลังโทรเข้า...',
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.textOnDarkMuted,
                ),
              ),
              const Spacer(flex: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CallButton(
                    icon: Icons.call_end_rounded,
                    color: AppColors.berry,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  _CallButton(
                    icon: Icons.call_rounded,
                    color: const Color(0xFF3E9142),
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
