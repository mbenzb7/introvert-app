import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_info.dart';
import '../services/auth_service.dart';
import '../services/journal_service.dart';
import '../services/panic_stats_service.dart';
import '../services/profile_photo_service.dart';
import '../services/sync_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/badges_card.dart';
import '../widgets/energy_summary_card.dart';
import '../widgets/personality_card.dart';
import '../widgets/sync_card.dart';
import '../widgets/verify_email_card.dart';
import 'auth_screen.dart';
import 'energy_settings_screen.dart';
import 'theme_screen.dart';

/// แท็บโปรไฟล์: บัญชี, สรุปการเข้าสังคม, สถิติการใช้งาน, ตั้งค่า, จัดการข้อมูล และ About
/// ข้อมูลสถิติทั้งหมดอยู่ในเครื่อง จึงดูได้โดยไม่ต้องเข้าสู่ระบบ
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  JournalStats? _journal;
  PanicStats? _panic;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final j = await JournalService.instance.getStats();
    final p = await PanicStatsService.instance.getStats();
    if (!mounted) return;
    setState(() {
      _journal = j;
      _panic = p;
    });
  }

  Future<void> _pickLanguage() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.card,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in const [('th', 'ไทย'), ('en', 'English')])
              ListTile(
                title: Text(entry.$2, style: AppTextStyles.body),
                trailing: AppLang.instance.code == entry.$1
                    ? Icon(Icons.check_rounded, color: AppColors.berry)
                    : null,
                onTap: () => Navigator.of(ctx).pop(entry.$1),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      await AppLang.instance.set(picked);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _exportJournal() async {
    final stats = await JournalService.instance.getStats();
    if (!mounted) return;
    if (stats.totalEntries == 0) {
      _snack('ยังไม่มีบันทึกให้ส่งออก');
      return;
    }
    final text = await JournalService.instance.exportAsText();
    await Clipboard.setData(ClipboardData(text: tr(text)));
    if (!mounted) return;
    _snack('คัดลอกบันทึก ${stats.totalEntries} วัน แล้ว นำไปวางในโน้ตหรือแชทเพื่อเก็บไว้ได้');
  }

  Future<void> _deleteJournal() async {
    final stats = await JournalService.instance.getStats();
    if (!mounted) return;
    if (stats.totalEntries == 0) {
      _snack('ยังไม่มีบันทึกให้ลบ');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ลบบันทึกทั้งหมด?'),
        content: Text(
          'จะลบบันทึก ${stats.totalEntries} วัน ออกจากเครื่องนี้ และกู้คืนไม่ได้\n'
          'แนะนำให้ส่งออกเก็บไว้ก่อน',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('ลบทั้งหมด', style: TextStyle(color: AppColors.berry)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await JournalService.instance.clearAll();
    await _loadStats();
    if (!mounted) return;
    _snack('ลบบันทึกทั้งหมดแล้ว');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('โปรไฟล์', style: AppTextStyles.sectionHeading),
      ),
      // ใช้ SingleChildScrollView + Column (สร้างครบทุกการ์ดครั้งเดียว) แทน ListView แบบ lazy
      // เพราะการ์ดที่โหลดข้อมูลแล้วความสูงเปลี่ยน จะทำให้หน้าเด้งตอนเลื่อนขึ้น
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _AccountCard(),
          const VerifyEmailCard(),
          const SizedBox(height: 14),
          const PersonalityCard(),
          _heading('Badge'),
          const BadgesCard(),
          _heading('สรุปการเข้าสังคม'),
          const EnergySummaryCard(),
          _heading('สถิติการใช้งาน'),
          _usageCard(),
          _heading('ตั้งค่า'),
          _actionCard(
            icon: Icons.palette_outlined,
            title: 'ธีมและโหมดมืด',
            subtitle: 'เลือกโหมดสว่าง/มืด และชุดสีของแอป',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ThemeScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _actionCard(
            icon: Icons.language_rounded,
            title: 'ภาษา / Language',
            subtitle: AppLang.instance.isEn ? 'English' : 'ไทย',
            onTap: _pickLanguage,
          ),
          const SizedBox(height: 10),
          _actionCard(
            icon: Icons.tune_rounded,
            title: 'ตั้งค่าพลังงานทางสังคม',
            subtitle: 'ปรับ % ที่ลดต่อครั้ง และเวลาพักที่แนะนำ',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EnergySettingsScreen()),
            ),
          ),
          _heading('ข้อมูลของฉัน'),
          const SyncCard(),
          const SizedBox(height: 10),
          _actionCard(
            icon: Icons.ios_share_rounded,
            title: 'ส่งออกบันทึกประจำวัน',
            subtitle: 'คัดลอกบันทึกทั้งหมดเป็นข้อความ',
            onTap: _exportJournal,
          ),
          const SizedBox(height: 10),
          _actionCard(
            icon: Icons.delete_outline_rounded,
            title: 'ลบบันทึกประจำวันทั้งหมด',
            subtitle: 'ลบออกจากเครื่องนี้ กู้คืนไม่ได้',
            danger: true,
            onTap: _deleteJournal,
          ),
          _heading('เกี่ยวกับแอป'),
          _aboutCard(),
          StreamBuilder<User?>(
            initialData: AuthService.instance.currentUser,
            stream: AuthService.instance.authStateChanges,
            builder: (context, snap) {
              if (snap.data == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 22),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _confirmSignOut,
                    icon: const Icon(Icons.logout_rounded, size: 20),
                    label: const Text('ออกจากระบบ'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.berry,
                      side: BorderSide(color: AppColors.berry),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
        ),
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ออกจากระบบ?'),
        content: const Text('ข้อมูลในเครื่องนี้ยังอยู่ครบ เข้าสู่ระบบใหม่ได้ทุกเมื่อ'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ยกเลิก')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('ออกจากระบบ')),
        ],
      ),
    );
    if (ok == true) {
      // ส่งข้อมูลล่าสุด (รวมรูปโปรไฟล์) ขึ้นบัญชีก่อนออก ไม่งั้นสลับบัญชีแล้วของที่ยังไม่ซิงค์จะหาย
      await SyncService.instance.flush();
      await AuthService.instance.signOut();
    }
  }

  Widget _heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(text, style: AppTextStyles.sectionHeading),
    );
  }

  Widget _usageCard() {
    final j = _journal;
    final p = _panic;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('บันทึกประจำวัน', style: AppTextStyles.eyebrow),
          const SizedBox(height: 10),
          Row(
            children: [
              _stat('${j?.totalEntries ?? '-'}', 'วันที่เขียนทั้งหมด'),
              _divider(),
              _stat('${j?.currentStreak ?? '-'}', 'ต่อเนื่องตอนนี้ (วัน)'),
              _divider(),
              _stat('${j?.longestStreak ?? '-'}', 'ต่อเนื่องสูงสุด (วัน)'),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: AppColors.paperSoft),
          const SizedBox(height: 18),
          Text('ปุ่มฉุกเฉิน', style: AppTextStyles.eyebrow),
          const SizedBox(height: 10),
          Row(
            children: [
              _stat('${p?.last7Days ?? '-'}', '7 วันล่าสุด (ครั้ง)'),
              _divider(),
              _stat('${p?.last30Days ?? '-'}', '30 วันล่าสุด (ครั้ง)'),
              _divider(),
              _stat('${p?.total ?? '-'}', 'ทั้งหมด (ครั้ง)'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppTextStyles.greeting.copyWith(fontSize: 24, color: AppColors.berry)),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.eyebrow, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 40, color: AppColors.paperSoft);

  Widget _actionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    final color = danger ? AppColors.berry : AppColors.textStrong;
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: danger ? AppColors.berrySoft : AppColors.paper,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.berry, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.sectionHeading.copyWith(color: color)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTextStyles.body),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.slateSoft),
            ],
          ),
        ),
      ),
    );
  }

  Widget _aboutCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppInfo.name, style: AppTextStyles.sectionHeading),
          const SizedBox(height: 4),
          Text(AppInfo.tagline, style: AppTextStyles.body),
          const SizedBox(height: 10),
          Text('เวอร์ชัน ${AppInfo.version} (build ${AppInfo.build})', style: AppTextStyles.eyebrow),
        ],
      ),
    );
  }
}

// ---------------- บัญชี ----------------

class _AccountCard extends StatefulWidget {
  const _AccountCard();

  @override
  State<_AccountCard> createState() => _AccountCardState();
}

class _AccountCardState extends State<_AccountCard> {
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _loadPhoto();
    ProfilePhotoService.instance.changed.addListener(_loadPhoto);
  }

  @override
  void dispose() {
    ProfilePhotoService.instance.changed.removeListener(_loadPhoto);
    super.dispose();
  }

  Future<void> _loadPhoto() async {
    final path = await ProfilePhotoService.instance.getPath();
    if (!mounted) return;
    setState(() => _photoPath = path);
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final path = await ProfilePhotoService.instance.pick(source);
      if (!mounted) return;
      if (path != null) {
        setState(() => _photoPath = path);
        SyncService.instance.syncNow();
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('เปิดรูปไม่ได้ ลองใหม่อีกครั้ง')),
      );
    }
  }

  Future<void> _removePhoto() async {
    await ProfilePhotoService.instance.clear();
    SyncService.instance.syncNow();
    if (!mounted) return;
    setState(() => _photoPath = null);
  }

  void _showPhotoOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.photo_library_rounded, color: AppColors.berry),
                title: const Text('เลือกจากแกลเลอรี'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pick(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_camera_rounded, color: AppColors.berry),
                title: const Text('ถ่ายรูปใหม่'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pick(ImageSource.camera);
                },
              ),
              if (_photoPath != null)
                ListTile(
                  leading: Icon(Icons.delete_outline_rounded, color: AppColors.berry),
                  title: const Text('ลบรูปโปรไฟล์'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _removePhoto();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// รูปโปรไฟล์ แตะเพื่อเปลี่ยน (มีไอคอนกล้องเล็กๆ ที่มุม)
  Widget _avatar({required Widget fallback, required Color fallbackBg}) {
    final path = _photoPath;
    return GestureDetector(
      onTap: _showPhotoOptions,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: fallbackBg,
            backgroundImage: path != null ? FileImage(File(path)) : null,
            child: path == null ? fallback : null,
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.berry,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.card, width: 2),
              ),
              child: const Icon(Icons.photo_camera_rounded, size: 12, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.authStateChanges,
      builder: (context, snapshot) {
        final user = snapshot.data;
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
          ),
          child: user == null ? _signedOut(context) : _signedIn(user),
        );
      },
    );
  }

  Widget _signedOut(BuildContext context) {
    return Row(
      children: [
        _avatar(
          fallback: Icon(Icons.person_outline_rounded, color: AppColors.slate, size: 28),
          fallbackBg: AppColors.paperSoft,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ยังไม่ได้เข้าสู่ระบบ', style: AppTextStyles.sectionHeading),
              const SizedBox(height: 2),
              Text('ตอนนี้ข้อมูลทั้งหมดเก็บในเครื่องนี้เท่านั้น', style: AppTextStyles.body),
            ],
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AuthScreen()),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.berry,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('เข้าสู่ระบบ'),
        ),
      ],
    );
  }

  Widget _signedIn(User user) {
    final email = user.email ?? 'ไม่ทราบอีเมล';
    return Row(
      children: [
        _avatar(
          fallback: Text(
            email.isNotEmpty ? email[0].toUpperCase() : '?',
            style: AppTextStyles.greeting.copyWith(color: AppColors.berry),
          ),
          fallbackBg: AppColors.berrySoft,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('เข้าสู่ระบบด้วย', style: AppTextStyles.eyebrow),
              Text(email, style: AppTextStyles.sectionHeading, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }
}
