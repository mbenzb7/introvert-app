import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../services/auth_service.dart';
import '../services/sync_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// การ์ดสถานะการซิงค์ข้อมูลกับบัญชี (ในหน้าโปรไฟล์)
class SyncCard extends StatefulWidget {
  const SyncCard({super.key});

  @override
  State<SyncCard> createState() => _SyncCardState();
}

class _SyncCardState extends State<SyncCard> {
  DateTime? _lastAt;

  @override
  void initState() {
    super.initState();
    SyncService.instance.getLastSyncAt().then((d) {
      if (mounted) setState(() => _lastAt = d);
    });
  }

  String _fmt(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final now = DateTime.now();
    final sameDay = d.year == now.year && d.month == now.month && d.day == now.day;
    final time = '${two(d.hour)}:${two(d.minute)}';
    return sameDay ? 'วันนี้ $time' : '${two(d.day)}/${two(d.month)}/${d.year} $time';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      initialData: AuthService.instance.currentUser,
      stream: AuthService.instance.authStateChanges,
      builder: (context, snap) {
        final signedIn = snap.data != null;
        return ValueListenableBuilder<SyncStatus>(
          valueListenable: SyncService.instance.status,
          builder: (context, st, _) {
            final syncing = st.state == SyncState.syncing;
            final last = st.lastAt ?? _lastAt;
            String sub;
            final verified = AuthService.instance.isVerified;
            if (!signedIn) {
              sub = 'เข้าสู่ระบบเพื่อสำรองข้อมูลและใช้ต่อข้ามเครื่องได้';
            } else if (!verified) {
              sub = 'ยืนยันอีเมลก่อนจึงจะซิงค์ได้ (ดูการ์ดด้านบน)';
            } else if (syncing) {
              sub = 'กำลังซิงค์...';
            } else if (st.state == SyncState.error) {
              sub = st.message ?? 'ซิงค์ไม่สำเร็จ';
            } else if (last != null) {
              sub = 'ซิงค์ล่าสุด ${_fmt(last)}';
            } else {
              sub = 'ยังไม่เคยซิงค์';
            }
            final isError = signedIn && st.state == SyncState.error;
            return Material(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.paper,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        signedIn ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                        color: isError ? AppColors.berry : AppColors.slate,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ซิงค์ข้อมูลกับบัญชี',
                              style: AppTextStyles.sectionHeading),
                          const SizedBox(height: 2),
                          Text(sub,
                              style: AppTextStyles.body.copyWith(
                                  color: isError
                                      ? AppColors.berry
                                      : AppColors.textMuted)),
                        ],
                      ),
                    ),
                    if (signedIn && AuthService.instance.isVerified) ...[
                      const SizedBox(width: 8),
                      syncing
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : IconButton(
                              tooltip: tr('ซิงค์ตอนนี้'),
                              icon: Icon(Icons.sync_rounded,
                                  color: AppColors.berry),
                              onPressed: () => SyncService.instance.syncNow(),
                            ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
