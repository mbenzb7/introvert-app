import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../services/auth_service.dart';
import '../services/sync_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// แจ้งให้ยืนยันอีเมล (แสดงเมื่อล็อกอินแล้วแต่ยังไม่ได้กดลิงก์ยืนยัน)
class VerifyEmailCard extends StatefulWidget {
  const VerifyEmailCard({super.key});

  @override
  State<VerifyEmailCard> createState() => _VerifyEmailCardState();
}

class _VerifyEmailCardState extends State<VerifyEmailCard>
    with WidgetsBindingObserver {
  static const _cooldownSeconds = 60;

  bool _checking = false;
  bool _sending = false;
  int _cooldown = 0;
  String? _note;
  Timer? _timer;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // ตรวจอัตโนมัติทุก 4 วินาทีระหว่างที่การ์ดนี้เปิดอยู่ (ผู้ใช้กดลิงก์ในอีเมลเสร็จก็ผ่านเอง)
    _poll = Timer.periodic(const Duration(seconds: 4), (_) => _autoCheck());
    _autoCheck();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // กลับมาจากแอปอีเมล: ตรวจทันที
    if (state == AppLifecycleState.resumed) _autoCheck();
  }

  bool _autoChecking = false;

  Future<void> _autoCheck() async {
    if (_autoChecking || _checking) return;
    if (AuthService.instance.currentUser == null || AuthService.instance.isVerified) {
      return;
    }
    _autoChecking = true;
    final ok = await AuthService.instance.refreshVerified();
    _autoChecking = false;
    if (!mounted || !ok) return;
    setState(() => _note = null);
    SyncService.instance.syncNow();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _resend() async {
    if (_sending || _cooldown > 0) return;
    setState(() {
      _sending = true;
      _note = null;
    });
    final r = await AuthService.instance.sendVerificationEmail();
    if (!mounted) return;
    setState(() {
      _sending = false;
      _note = r.ok ? 'ส่งลิงก์ใหม่แล้ว ตรวจกล่องจดหมาย (รวมถึงสแปม)' : r.error;
      if (r.ok) _cooldown = _cooldownSeconds;
    });
    if (r.ok) {
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return t.cancel();
        setState(() => _cooldown--);
        if (_cooldown <= 0) t.cancel();
      });
    }
  }

  Future<void> _check() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _note = null;
    });
    final ok = await AuthService.instance.refreshVerified();
    if (!mounted) return;
    setState(() {
      _checking = false;
      _note = ok ? null : 'ยังไม่พบการยืนยัน ลองกดลิงก์ในอีเมลก่อน แล้วกดตรวจสอบอีกครั้ง';
    });
    if (ok) SyncService.instance.syncNow();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      initialData: AuthService.instance.currentUser,
      stream: AuthService.instance.authStateChanges,
      builder: (context, snap) {
        final user = snap.data;
        if (user == null || AuthService.instance.isVerified) {
          return const SizedBox.shrink();
        }
        return Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.berrySoft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.mark_email_unread_rounded,
                      color: AppColors.berry, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('ยืนยันอีเมลของคุณ',
                        style: AppTextStyles.sectionHeading),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'เราส่งลิงก์ยืนยันไปที่ ${user.email ?? 'อีเมลของคุณ'} แล้ว กดลิงก์ในอีเมล แล้วกลับมาที่แอป ระบบจะตรวจให้เองอัตโนมัติ (ข้อมูลในเครื่องใช้ได้ตามปกติ)',
                style: AppTextStyles.body.copyWith(color: AppColors.textStrong),
              ),
              if (_note != null) ...[
                const SizedBox(height: 8),
                Text(_note!,
                    style: AppTextStyles.body.copyWith(color: AppColors.berry)),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _checking ? null : _check,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.berry,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _checking
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('ตรวจสอบเลย'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: (_sending || _cooldown > 0) ? null : _resend,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.berry,
                        side: BorderSide(color: AppColors.berry),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(_cooldown > 0
                          ? 'ส่งใหม่ใน ${_cooldown}s'
                          : 'ส่งลิงก์อีกครั้ง'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
