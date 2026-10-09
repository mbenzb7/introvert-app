import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../services/personality_quiz_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'panic_screen.dart';
import 'personality_quiz_screen.dart';

/// แท็บเครื่องมือ: รวมเครื่องมือทั้งหมดของแอปไว้ในที่เดียว
/// โทรปลอม: ที่นี่คือที่ตั้งค่า (ชื่อผู้โทร/เวลา) ส่วนการกดโทรจริงอยู่ที่การ์ดบนหน้าแรก
/// โทรปลอมและหาเรื่องคุยทำงานผ่าน callback จาก HomeScreen (ใช้สถานะเดียวกับหน้าแรก)
class ToolsScreen extends StatefulWidget {
  final String fakeCallSummary;
  final VoidCallback onFakeCallSettings;
  final VoidCallback onConversationStarter;

  const ToolsScreen({
    super.key,
    required this.fakeCallSummary,
    required this.onFakeCallSettings,
    required this.onConversationStarter,
  });

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  PersonalityResult? _result;

  @override
  void initState() {
    super.initState();
    _loadResult();
  }

  Future<void> _loadResult() async {
    final r = await PersonalityQuizService.instance.getResult();
    if (!mounted) return;
    setState(() => _result = r);
  }

  Future<void> _openQuiz() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PersonalityQuizScreen()),
    );
    _loadResult();
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('เครื่องมือ', style: AppTextStyles.sectionHeading),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        children: [
          _group('ช่วยออกจากสถานการณ์'),
          _tool(
            icon: Icons.settings_phone_rounded,
            color: AppColors.berry,
            title: 'ตั้งค่าโทรปลอม',
            subtitle: '${widget.fakeCallSummary} • กดโทรได้ที่หน้าแรก',
            onTap: widget.onFakeCallSettings,
          ),
          const SizedBox(height: 10),
          _tool(
            icon: Icons.bolt_rounded,
            color: AppColors.gold,
            title: 'ปุ่มฉุกเฉิน',
            subtitle: 'หายใจให้สงบ พร้อมข้อความขอตัวที่คัดลอกได้',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PanicScreen()),
            ),
          ),
          _group('ช่วยคุย'),
          _tool(
            icon: Icons.chat_bubble_outline_rounded,
            color: AppColors.slate,
            title: 'หาเรื่องคุย',
            subtitle: 'สุ่มคำถามเปิดบทสนทนาตามสถานการณ์',
            onTap: widget.onConversationStarter,
          ),
          _group('รู้จักตัวเอง'),
          _tool(
            icon: Icons.psychology_alt_rounded,
            color: AppColors.berry,
            title: 'แบบทดสอบ Introvert–Extrovert',
            subtitle: r == null
                ? '12 ข้อ ใช้เวลาไม่ถึง 3 นาที'
                : r.canRetake
                    ? 'ผลล่าสุด: Introvert ${r.percent}% • ทำใหม่ได้แล้ว'
                    : 'ผลล่าสุด: Introvert ${r.percent}% • ทำใหม่ได้อีก ${r.daysUntilRetake} วัน',
            onTap: _openQuiz,
          ),
        ],
      ),
    );
  }

  Widget _group(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(text, style: AppTextStyles.eyebrow),
    );
  }

  Widget _tool({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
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
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.sectionHeading),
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
}
