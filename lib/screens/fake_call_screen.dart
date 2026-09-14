import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class FakeCallScreen extends StatelessWidget {
  final String callerName;

  const FakeCallScreen({super.key, this.callerName = 'ไม่ทราบชื่อ'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.inkDeep,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.slateSoft,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 64,
                  color: AppColors.inkDeep,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                callerName,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textOnDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'กำลังโทรเข้า...',
                style: TextStyle(fontSize: 15, color: AppColors.textOnDarkMuted),
              ),
              const Spacer(flex: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CallButton(
                    icon: Icons.call_end_rounded,
                    background: AppColors.berry,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  _CallButton(
                    icon: Icons.call_rounded,
                    background: const Color(0xFF3E9142),
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  final IconData icon;
  final Color background;
  final VoidCallback onTap;

  const _CallButton({
    required this.icon,
    required this.background,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(shape: BoxShape.circle, color: background),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}
