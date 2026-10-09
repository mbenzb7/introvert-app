import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../data/greetings.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/energy_gauge.dart';
import '../services/fake_call_service.dart';
import '../services/social_energy_service.dart';
import '../data/conversation_starters.dart';
import 'panic_screen.dart';
import 'dart:math';
import '../services/journal_service.dart';
import 'journal_history_screen.dart';
import 'articles_screen.dart';
import 'profile_screen.dart';
import 'tools_screen.dart';
import '../services/badge_service.dart';
import '../services/fake_call_settings_service.dart';
import '../services/fake_call_stats_service.dart';
import '../widgets/check_in_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ยังไม่ได้เข้าสู่ระบบ: เปิดแท็บโปรไฟล์ (3) ก่อน ถ้าเข้าสู่ระบบแล้วเปิดหน้าแรก (0)
  int _navIndex = FirebaseAuth.instance.currentUser == null ? 3 : 0;

  final TextEditingController _callerNameController =
      TextEditingController(text: 'แม่');

  // โหมดเวลา: 'ทันที' หรือ 'กำหนดเอง'
  String _timeMode = 'ทันที';
  final TextEditingController _customAmountController =
      TextEditingController(text: '15');
  String _customUnit = 'วินาที'; // 'วินาที' หรือ 'นาที'

  // ---------------- Social Energy Tracker (ข้อมูลจริง) ----------------
  SocialEnergyState? _energyState;
  bool _loggingInteraction = false;

  // ---------------- Conversation Starter ----------------
  String _starterCategory = 'ทั่วไป';
  String? _currentStarter;
  final Random _random = Random();

  // ---------------- Journal ----------------
  String? _todayJournalText;

  @override
  void initState() {
    super.initState();
    _callerNameController.addListener(() {
      setState(() {});
      _saveFakeCallSettings();
    });
    _customAmountController.addListener(() {
      setState(() {});
      _saveFakeCallSettings();
    });
    _loadFakeCallSettings();
    _loadEnergyState();
    _loadTodayJournal();
  }

  // ---------------- โทรปลอม: จำค่าที่ตั้งไว้ ----------------
  bool _fakeCallSettingsLoaded = false;

  Future<void> _loadFakeCallSettings() async {
    final saved = await FakeCallSettingsService.instance.load();
    if (!mounted) return;
    setState(() {
      _timeMode = saved.timeMode;
      _customUnit = saved.customUnit;
      _callerNameController.text = saved.callerName;
      _customAmountController.text = saved.customAmount;
      _fakeCallSettingsLoaded = true;
    });
  }

  /// บันทึกทุกครั้งที่ค่าเปลี่ยน (ไม่บันทึกระหว่างกำลังโหลดค่าเดิม)
  void _saveFakeCallSettings() {
    if (!_fakeCallSettingsLoaded) return;
    FakeCallSettingsService.instance.save(
      FakeCallSettings(
        callerName: _callerNameController.text,
        timeMode: _timeMode,
        customAmount: _customAmountController.text,
        customUnit: _customUnit,
      ),
    );
  }

  Future<void> _loadTodayJournal() async {
    final text = await JournalService.instance.getEntry(JournalService.instance.todayKey());
    if (!mounted) return;
    setState(() => _todayJournalText = text);
  }

  @override
  void dispose() {
    _callerNameController.dispose();
    _customAmountController.dispose();
    _articlesCanPop.dispose();
    super.dispose();
  }

  Future<void> _loadEnergyState() async {
    final state = await SocialEnergyService.instance.getState();
    BadgeService.instance.evaluate(); // วันก่อนหน้าอาจเพิ่งถูกนับเป็นวันพลังงานดี
    if (!mounted) return;
    setState(() => _energyState = state);
  }

  Future<void> _logSocialInteraction() async {
    if (_loggingInteraction) return;
    setState(() => _loggingInteraction = true);
    final state = await SocialEnergyService.instance.logInteraction();
    if (!mounted) return;
    setState(() {
      _energyState = state;
      _loggingInteraction = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('บันทึกการเข้าสังคมแล้ว')),
    );
  }

  // ---------------- Derived values (Fake Call) ----------------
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
      body: _navIndex == 3
          ? const ProfileScreen()
          : _navIndex == 2
              ? _buildArticlesTab()
              : _navIndex == 1
                  ? ToolsScreen(
                      fakeCallSummary: 'จาก "$_callerName" • $_selectedDelayLabel',
                      onFakeCallSettings: () => _openFakeCallSettings(context),
                      onConversationStarter: () => _openConversationStarter(context),
                    )
                  : SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
          children: [
            _buildGreeting(),
            _buildEnergyCard(),
            const CheckInCard(),
            _buildSectionHeading('ต้องออกจากสถานการณ์นี้เดี๋ยวนี้'),
            _buildEscapeCard(context),
            _buildSectionHeading(
              'เครื่องมือช่วยเหลือ',
              actionLabel: 'ดูทั้งหมด',
              onAction: () => setState(() => _navIndex = 1),
            ),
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
  /// คำทักทายตามช่วงเวลาจริง
  /// 05:00-10:59 เช้า, 11:00-12:59 เที่ยง, 13:00-16:59 บ่าย, 17:00-20:59 เย็น, 21:00-04:59 ดึก
  /// ประโยคทักทายเปลี่ยนวันละครั้ง (ไม่สุ่มใหม่ทุกครั้งที่สลับแท็บ)
  String _greetingText() => Greetings.forDay(DateTime.now());

  Widget _buildGreeting() {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 18),
      child: Text(
        _greetingText(),
        // ขนาดเดิม 22 ขยายขึ้น 15% = 25.3
        style: AppTextStyles.greeting.copyWith(fontSize: 22 * 1.15),
      ),
    );
  }

  // ---------------- Energy hero card ----------------
  Widget _buildEnergyCard() {
    final state = _energyState;
    final percent = state?.percent ?? 1.0;
    final count = state?.interactionCount ?? 0;
    final restMinutes = state?.recommendedRestMinutes ?? 0;
    final statusText = state?.statusMessage ?? 'กำลังโหลดข้อมูล...';

    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.inkDeep, AppColors.inkDeep2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'พลังงานทางสังคมวันนี้',
                      style: TextStyle(
                        color: AppColors.textOnDarkMuted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(statusText, style: AppTextStyles.energyStatus),
                  ],
                ),
              ),
              EnergyGauge(percent: percent),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _energyMetaItem('$count ครั้ง', 'การเข้าสังคมวันนี้'),
              const SizedBox(width: 28),
              _energyMetaItem('$restMinutes นาที', 'เวลาพักที่แนะนำ'),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _loggingInteraction ? null : _logSocialInteraction,
              icon: _loggingInteraction
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.inkDeep,
                      ),
                    )
                  : const Icon(Icons.add_rounded, size: 22),
              label: const Text(
                'บันทึกการเข้าสังคม',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.textOnDark,
                foregroundColor: AppColors.inkDeep,
                disabledBackgroundColor: AppColors.textOnDark.withOpacity(.6),
                disabledForegroundColor: AppColors.inkDeep,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _energyMetaItem(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            color: AppColors.textOnDark,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: AppColors.textOnDarkMuted, fontSize: 11),
        ),
      ],
    );
  }

  // ---------------- Section heading ----------------
  Widget _buildSectionHeading(String title,
      {String? actionLabel, VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyles.sectionHeading),
          if (actionLabel != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                child: Text(
                  actionLabel,
                  style: TextStyle(color: AppColors.slate, fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- Escape / fake call card ----------------
  Widget _buildEscapeCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Material(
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
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.call_rounded, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('โทรปลอมทันที', style: AppTextStyles.cardTitle),
                      const SizedBox(height: 3),
                      // สรุปการตั้งค่าปัจจุบัน (แก้ได้ที่แท็บเครื่องมือ)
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
    );
  }

  Future<void> _onFakeCallPressed(BuildContext context) async {
    try {
      final fsiOk = await FakeCallService.instance.canUseFullScreenIntent();
      if (!fsiOk && context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text('เปิดสิทธิ์แจ้งเตือนแบบเต็มจอ'),
            content: Text(
              'เพื่อให้สายเข้าเด้งขึ้นเต็มจอแม้ล็อกหน้าจออยู่ '
              'กรุณาเปิดสิทธิ์ "แจ้งเตือนแบบเต็มจอ" ให้แอปนี้',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text('ไว้ทีหลัง'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  FakeCallService.instance.openFullScreenIntentSettings();
                },
                child: Text('ไปตั้งค่า'),
              ),
            ],
          ),
        );
      }
      await FakeCallService.instance.scheduleFakeCall(
        delay: _selectedDelay,
        callerName: _callerName,
      );
      await FakeCallStatsService.instance.record();
      BadgeService.instance.evaluate();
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
                bottom: (MediaQuery.of(sheetContext).viewInsets.bottom >
                        MediaQuery.of(sheetContext).viewPadding.bottom
                    ? MediaQuery.of(sheetContext).viewInsets.bottom
                    : MediaQuery.of(sheetContext).viewPadding.bottom) +
                24,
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
                        color: AppColors.slateSoft,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  Text('ตั้งค่าโทรปลอม', style: AppTextStyles.sectionHeading),
                  const SizedBox(height: 18),
                  Text('ชื่อผู้โทร', style: AppTextStyles.body),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _callerNameController,
                    decoration: InputDecoration(
                      hintText: tr('เช่น แม่, เพื่อน'),
                      filled: true,
                      fillColor: AppColors.paperSoft,
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('เวลาก่อนสายเข้า', style: AppTextStyles.body),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.paperSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _timeMode,
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(value: 'ทันที', child: Text('ทันที')),
                          DropdownMenuItem(value: 'กำหนดเอง', child: Text('กำหนดเอง')),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setSheetState(() => _timeMode = value);
                          setState(() => _timeMode = value);
                          _saveFakeCallSettings();
                        },
                      ),
                    ),
                  ),
                  if (_timeMode == 'กำหนดเอง') ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _customAmountController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: '15',
                              filled: true,
                              fillColor: AppColors.paperSoft,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: AppColors.paperSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _customUnit,
                              items: const [
                                DropdownMenuItem(
                                    value: 'วินาที', child: Text('วินาที')),
                                DropdownMenuItem(value: 'นาที', child: Text('นาที')),
                              ],
                              onChanged: (value) {
                                if (value == null) return;
                                setSheetState(() => _customUnit = value);
                                setState(() => _customUnit = value);
                                _saveFakeCallSettings();
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.berry,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        children: [
          Expanded(
            child: _toolCard(
              icon: Icons.bolt_rounded,
              label: 'ปุ่มฉุกเฉิน',
              color: AppColors.gold,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PanicScreen()),
                );
              },
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _toolCard(
              icon: Icons.chat_bubble_outline_rounded,
              label: 'หาเรื่องคุย',
              color: AppColors.slate,
              onTap: () => _openConversationStarter(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolCard({
    required IconData icon,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.paperSoft),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 8),
              Text(label, style: AppTextStyles.body),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Conversation Starter sheet ----------------
  void _openConversationStarter(BuildContext context) {
    _currentStarter = ConversationStarters.starters(_starterCategory)[
        _random.nextInt(ConversationStarters.starters(_starterCategory).length)];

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
            void pickNew() {
              final list = ConversationStarters.starters(_starterCategory);
              setSheetState(() {
                _currentStarter = list[_random.nextInt(list.length)];
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 22,
                right: 22,
                top: 20,
                bottom: (MediaQuery.of(sheetContext).viewInsets.bottom >
                        MediaQuery.of(sheetContext).viewPadding.bottom
                    ? MediaQuery.of(sheetContext).viewInsets.bottom
                    : MediaQuery.of(sheetContext).viewPadding.bottom) +
                24,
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
                        color: AppColors.slateSoft,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  Text('หาเรื่องคุย', style: AppTextStyles.sectionHeading),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ConversationStarters.allCategories.map((cat) {
                      final selected = cat == _starterCategory;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        selectedColor: AppColors.berrySoft,
                        backgroundColor: AppColors.paperSoft,
                        labelStyle: TextStyle(
                          color: selected ? AppColors.berry : AppColors.textMuted,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                        onSelected: (_) {
                          _starterCategory = cat;
                          pickNew();
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.inkDeep,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _currentStarter ?? '',
                      style: AppTextStyles.journalQuestion.copyWith(
                        color: AppColors.textOnDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: pickNew,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('สุ่มหัวข้อใหม่'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.berry,
                        side: BorderSide(color: AppColors.berry),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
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

  // ---------------- Journal card ----------------
  Widget _buildJournalCard() {
    final hasEntry = _todayJournalText != null && _todayJournalText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _openJournalEditor(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.paperSoft),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'วันนี้รู้สึกอย่างไรหลังเจอผู้คน?',
                    style: AppTextStyles.journalQuestion,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    hasEntry ? _todayJournalText! : 'แตะเพื่อเริ่มเขียน…',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      color: hasEntry ? AppColors.textStrong : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const JournalHistoryScreen()),
            );
          },
          child: Text(
            'ดูบันทึกย้อนหลัง',
            style: TextStyle(
              color: AppColors.berry,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  void _openJournalEditor(BuildContext context) {
    final controller = TextEditingController(text: _todayJournalText ?? '');

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 22,
            right: 22,
            top: 20,
            bottom: (MediaQuery.of(sheetContext).viewInsets.bottom >
                        MediaQuery.of(sheetContext).viewPadding.bottom
                    ? MediaQuery.of(sheetContext).viewInsets.bottom
                    : MediaQuery.of(sheetContext).viewPadding.bottom) +
                24,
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
                    color: AppColors.slateSoft,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Text('วันนี้รู้สึกอย่างไรหลังเจอผู้คน?', style: AppTextStyles.sectionHeading),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                maxLines: 5,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: tr('เขียนสั้นๆ ก็ได้...'),
                  filled: true,
                  fillColor: AppColors.paperSoft,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await JournalService.instance.saveEntry(
                      JournalService.instance.todayKey(),
                      controller.text,
                    );
                    BadgeService.instance.evaluate();
                    if (!mounted) return;
                    setState(() {
                      _todayJournalText =
                          controller.text.trim().isEmpty ? null : controller.text.trim();
                    });
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('บันทึกแล้ว')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.berry,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('บันทึก'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------- Articles tab (nested navigator: แถบเมนูล่างอยู่ตอนอ่านบทความ) ----------------
  final GlobalKey<NavigatorState> _articlesNavKey = GlobalKey<NavigatorState>();
  final ValueNotifier<bool> _articlesCanPop = ValueNotifier(false);
  late final _ArticlesNavObserver _articlesObserver =
      _ArticlesNavObserver(() => _articlesCanPop.value =
          _articlesNavKey.currentState?.canPop() ?? false);

  Widget _buildArticlesTab() {
    return ValueListenableBuilder<bool>(
      valueListenable: _articlesCanPop,
      builder: (context, canPopInner, child) => PopScope(
        // กด Back ตอนอยู่ในบทความ → ปิดบทความก่อน (ไม่ออกจากแอป)
        canPop: !canPopInner,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _articlesNavKey.currentState?.maybePop();
        },
        child: child!,
      ),
      child: Navigator(
        key: _articlesNavKey,
        observers: [_articlesObserver],
        onGenerateRoute: (_) =>
            MaterialPageRoute(builder: (_) => const ArticlesScreen()),
      ),
    );
  }

  // ---------------- Bottom nav ----------------
  Widget _buildNavBar() {
    final items = [
      ('หน้าแรก', Icons.home_rounded),
      ('เครื่องมือ', Icons.build_rounded),
      ('บทความ', Icons.menu_book_rounded),
      ('โปรไฟล์', Icons.person_rounded),
    ];

    return BottomNavigationBar(
      currentIndex: _navIndex,
      onTap: (i) {
        // กดแท็บบทความซ้ำตอนอ่านบทความอยู่ → กลับไปรายการบทความ
        if (i == 2 && _navIndex == 2) {
          _articlesNavKey.currentState?.popUntil((r) => r.isFirst);
        }
        setState(() => _navIndex = i);
        if (i == 0) {
          // กลับมาหน้าแรก: โหลดข้อมูลใหม่ (เผื่อเปลี่ยนการตั้งค่าหรือข้อมูลจากแท็บอื่น)
          _loadEnergyState();
          _loadTodayJournal();
        }
      },
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.card,
      selectedItemColor: AppColors.berry,
      unselectedItemColor: AppColors.slateSoft,
      items: items
          .map((e) => BottomNavigationBarItem(icon: Icon(e.$2), label: tr(e.$1)))
          .toList(),
    );
  }
}

class _ArticlesNavObserver extends NavigatorObserver {
  _ArticlesNavObserver(this.onChange);
  final VoidCallback onChange;

  void _notify() => WidgetsBinding.instance.addPostFrameCallback((_) => onChange());

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _notify();
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _notify();
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _notify();
}
