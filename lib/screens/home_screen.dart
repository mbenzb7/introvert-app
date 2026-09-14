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
  int _navIndex = 0;

  final TextEditingController _callerNameController =
      TextEditingController(text: 'แม่');

  // โหมดเวลา: 'ทันที' หรือ 'กำหนดเอง'
  String _timeMode = 'ทันที';
  final TextEditingController _customAmountController =
      TextEditingController(text: '15');
  String _customUnit = 'นาที'; // 'วินาที' หรือ 'นาที'

  @override
  void initState() {
    super.initState();
    _callerNameController.addListener(() => setState(() {}));
    _customAmountController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _callerNameController.dispose();
    _customAmountController.dispose();
    super.dispose();
  }

  // ---------------- Derived values ----------------
  Duration get _selectedDelay {
    if (_timeMode == 'ทันที') return const Duration(seconds: 5);
    final amount = int.tryParse(_customAmountController.text) ?? 1;
    return _customUnit == 'วินาที'
        ? Duration(seconds: amount)
        : Duration(minutes: amount);
  }

  String get _selectedDelayLabel {
    if (_timeMode == 'ทันที') return 'ทันที';
    final amount = _customAmountController.text.trim().isEmpty
        ? '0'
        : _customAmountController.text.trim();
    return '$amount $_customUnit';
  }

  String get _callerName => _callerNameController.text.trim().isEmpty
      ? 'ไม่ทราบชื่อ'
      : _callerNameController.text.trim();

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
            _buildEscapeCard(context),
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

  // ---------------- Escape / fake call card ----------------
  Widget _buildEscapeCard(BuildContext context) {
    return Stack(
      children: [
        Material(
          color: AppColors.berry,
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: () => _onFakeCallPressed(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 44, 20),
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
                          'จาก "$_callerName" • $_selectedDelayLabel',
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
        ),
        Positioned(
          top: 0,
          bottom: 0,
          right: 14,
          child: Center(
            child: GestureDetector(
              onTap: () => _openFakeCallSettings(context),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.settings_rounded,
                    size: 16, color: AppColors.textOnDark),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _onFakeCallPressed(BuildContext context) async {
    try {
      await FakeCallService.instance.scheduleFakeCall(
        delay: _selectedDelay,
        callerName: _callerName,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ตั้งเวลาโทรปลอม: $_selectedDelayLabel')),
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

  // ---------------- Settings bottom sheet ----------------
  void _openFakeCallSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 22,
                right: 22,
                top: 20,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: AppColors.paperSoft,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  Text('ตั้งค่าโทรปลอม', style: AppTextStyles.sectionHeading),
                  const SizedBox(height: 20),

                  // ชื่อผู้โทร
                  Text('ชื่อผู้โทร',
                      style: AppTextStyles.body
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.paperSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      controller: _callerNameController,
                      maxLength: 20,
                      style: const TextStyle(
                        fontSize: 15,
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
                  const SizedBox(height: 20),

                  // เวลาก่อนสายเข้า
                  Text('เวลาก่อนสายเข้า',
                      style: AppTextStyles.body
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),

                  // Dropdown เลือกโหมด: ทันที / กำหนดเอง
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.paperSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _timeMode,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: AppColors.textMuted),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textStrong,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'ทันที', child: Text('ทันที')),
                          DropdownMenuItem(
                              value: 'กำหนดเอง', child: Text('กำหนดเอง')),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setSheetState(() => _timeMode = value);
                          setState(() {});
                        },
                      ),
                    ),
                  ),

                  // ถ้าเลือก "กำหนดเอง" โชว์ช่องเลข + หน่วยเวลา
                  if (_timeMode == 'กำหนดเอง') ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: AppColors.paperSoft,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: TextField(
                              controller: _customAmountController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textStrong,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                                hintText: '15',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: AppColors.paperSoft,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _customUnit,
                                isExpanded: true,
                                icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.textMuted),
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textStrong,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                      value: 'วินาที', child: Text('วินาที')),
                                  DropdownMenuItem(
                                      value: 'นาที', child: Text('นาที')),
                                ],
                                onChanged: (value) {
                                  if (value == null) return;
                                  setSheetState(() => _customUnit = value);
                                  setState(() {});
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.inkDeep,
                        foregroundColor: AppColors.textOnDark,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('เสร็จสิ้น'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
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
            style: const TextStyle(
                fontSize: 12, color: AppColors.textMuted, height: 1.4),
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
          Text('วันนี้รู้สึกอย่างไรหลังเจอผู้คน?',
              style: AppTextStyles.journalQuestion),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                Text(items[index].$2,
                    style: AppTextStyles.navLabel.copyWith(color: color)),
              ],
            ),
          );
        }),
      ),
    );
  }
}
