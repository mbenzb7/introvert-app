import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../services/journal_service.dart';

/// หน้าแสดงบันทึกประจำวันย้อนหลังทั้งหมด เรียงจากล่าสุดไปเก่าสุด
class JournalHistoryScreen extends StatefulWidget {
  const JournalHistoryScreen({super.key});

  @override
  State<JournalHistoryScreen> createState() => _JournalHistoryScreenState();
}

class _JournalHistoryScreenState extends State<JournalHistoryScreen> {
  List<MapEntry<String, String>>? _entries;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final entries = await JournalService.instance.getAllEntriesSorted();
    if (!mounted) return;
    setState(() => _entries = entries);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        elevation: 0,
        foregroundColor: AppColors.textStrong,
        title: Text('บันทึกย้อนหลัง', style: AppTextStyles.sectionHeading),
      ),
      body: _entries == null
          ? const Center(child: CircularProgressIndicator())
          : _entries!.isEmpty
              ? Center(
                  child: Text(
                    'ยังไม่มีบันทึกที่บันทึกไว้',
                    style: AppTextStyles.body,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(22),
                  itemCount: _entries!.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final entry = _entries![index];
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.paperSoft),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.key,
                            style: AppTextStyles.eyebrow,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            entry.value,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textStrong,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
