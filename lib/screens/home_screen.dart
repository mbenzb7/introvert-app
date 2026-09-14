import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/energy_gauge.dart';
import '../services/fake_call_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedChip = 0; // 0 = ทันที, 1 = 15 นาที, 2 = 30 นาที
  int _navIndex = 0;

  final List<String> _chipLabels = const ['ทันที', '15 นาที', '30 นาที'];
  final TextEditingController _callerNameController =
      TextEditingController(text: 'แม่');

  @override
  void initState() {
    super.initState();
    _callerNameController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _callerNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
          children: [
            _buildGreeting(),
            _buildEnergyCard(),
            _buildSectionHeading('ต้องออกจากสถานการณ์นี้เดี๋ยวนี้'),
            _buildCallerNameField(),
            const SizedBox(height: 12),
            _buildEscapeCard(context),
            const SizedBox(height: 12),
            _buildEscapeChips(),
            _buildSectionHeading('เครื่องมือช่วยเหลือ', actionLabel: 'ดูทั้งหมด'),
            _buildToolGrid(),
            _buildSectionHeading('บันทึกวันนี้'),
            _buildJournalCard(),
          ],
        ),
      ),
      bottomNavigationBar: _buildNavBar(),
    );
  }

  // ---------------- Greeting ----------------
  Widget _buildGreeting() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 14, 2, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('วันพฤหัสบดี, 4 กันยายน', style: AppTextStyles.eyebrow),
          const SizedBox(height: 4),
          Text('สวัสดีตอนเย็น', style: AppTextStyles.greeting),
        ],
      ),
    );
  }

  // ---------------- Energy hero card ----------------
  Widget _buildEnergyCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.inkDeep, AppColors.inkDeep2],
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'พลังงานทางสังคมวันนี้',
                      style: TextStyle(
                        fontSize: 14.5,
                        color: AppColors.textOnDarkMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'เหลือพอสำหรับกิจกรรมเบาๆ ก่อนควรพัก',
                      style: AppTextStyles.energyStatus,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              const EnergyGauge(percent: 0.58),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0x1FF1EDE3), width: 1),
              ),
            ),
            child: Row(
              children: [
                _energyMetaItem('3 ครั้ง', 'การเข้าสังคมวันนี้'),
                const SizedBox(width: 18),
                _energyMetaItem('20 นาที', 'เวลาพักที่แนะนำ'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _energyMetaItem(String value, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textOnDarkMuted,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Section heading ----------------
  Widget _buildSectionHeading(String title, {String? actionLabel}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 30, 2, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(title, style: AppTextStyles.sectionHeading),
          if (actionLabel != null)
            Text(actionLabel, style: AppTextStyles.body),
        ],
      ),
    );
  }

  // ---------------- Caller name input ----------------
  Widget _buildCallerNameField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.paperSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(
            'ชื่อผู้โทร',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _callerNameController,
              textAlign: TextAlign.right,
              maxLength: 20,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textStrong,
              ),
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
                isDense: true,
                hintText: 'เช่น แม่, เพื่อน, ที่ทำงาน',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Escape / fake call card ----------------
  Widget _buildEscapeCard(BuildContext context) {
    return Material(
      color: AppColors.berry,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => _onFakeCallPressed(context),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.call_rounded,
                    color: AppColors.textOnDark, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('โทรปลอมทันที', style: AppTextStyles.cardTitle),
                    const SizedBox(height: 3),
                    Text(
                      'สายเรียกเข้าจาก "${_callerNameController.text.trim().isEmpty ? 'ไม่ทราบชื่อ' : _callerNameController.text.trim()}"',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(.78),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // "ทันที" ตั้งเป็น 5 วินาทีเพื่อให้ทดสอบเห็นผลเร็ว ส่วน 15/30 นาทีคือของจริง
  static const List<Duration> _chipDelays = [
    Duration(seconds: 5),
    Duration(minutes: 15),
    Duration(minutes: 30),
  ];

  Future<void> _onFakeCallPressed(BuildContext context) async {
    final callerName = _callerNameController.text.trim().isEmpty
        ? 'ไม่ทราบชื่อ'
        : _callerNameController.text.trim();

    try {
      await FakeCallService.instance.scheduleFakeCall(
        delay: _chipDelays[_selectedChip],
        callerName: callerName,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ตั้งเวลาโทรปลอม: ${_chipLabels[_selectedChip]}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เกิดข้อผิดพลาด: $e')),
        );
      }
    }
  }

  Widget _buildEscapeChips() {
    return Row(
      children: List.generate(_chipLabels.length, (index) {
        final isActive = _selectedChip == index;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == 2 ? 0 : 8),
            child: GestureDetector(
              onTap: () => setState(() => _selectedChip = index),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.inkDeep : AppColors.paperSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _chipLabels[index],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isActive ? AppColors.textOnDark : AppColors.textStrong,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  // ---------------- Tool grid ----------------
  Widget _buildToolGrid() {
    return Row(
      children: [
        Expanded(
          child: _toolCard(
            icon: Icons.warning_amber_rounded,
            iconBg: AppColors.slateSoft,
            iconColor: AppColors.inkDeep2,
            title: 'ปุ่มฉุกเฉิน',
            subtitle: 'ข้ออ้างออกจากวงสนทนาแบบเงียบๆ',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _toolCard(
            icon: Icons.chat_bubble_outline_rounded,
            iconBg: AppColors.goldSoft,
            iconColor: const Color(0xFF8A6A1F),
            title: 'หาเรื่องคุย',
            subtitle: 'สุ่มคำถามเปิดบทสนทนาง่ายๆ',
          ),
        ),
      ],
    );
  }

  Widget _toolCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.paperSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(height: 26),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textStrong,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.4),
          ),
        ],
      ),
    );
  }

  // ---------------- Journal card ----------------
  Widget _buildJournalCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.paperSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('วันนี้รู้สึกอย่างไรหลังเจอผู้คน?', style: AppTextStyles.journalQuestion),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'แตะเพื่อเริ่มเขียน…',
              style: TextStyle(fontSize: 13.5, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Bottom nav ----------------
  Widget _buildNavBar() {
    final items = [
      (Icons.home_rounded, 'หน้าแรก'),
      (Icons.grid_view_rounded, 'เครื่องมือ'),
      (Icons.article_outlined, 'บทความ'),
      (Icons.person_outline_rounded, 'โปรไฟล์'),
    ];

    return Container(
      height: 84,
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: AppColors.paper.withOpacity(.95),
        border: const Border(
          top: BorderSide(color: Color(0x14232620), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isActive = _navIndex == index;
          final color = isActive ? AppColors.inkDeep : AppColors.textMuted;
          return GestureDetector(
            onTap: () => setState(() => _navIndex = index),
            child: Column(
              children: [
                Icon(items[index].$1, size: 22, color: color),
                const SizedBox(height: 5),
                Text(items[index].$2, style: AppTextStyles.navLabel.copyWith(color: color)),
              ],
            ),
          );
        }),
      ),
    );
  }
}
