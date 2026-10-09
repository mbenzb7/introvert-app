import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../services/article_read_service.dart';
import '../services/article_release_service.dart';
import '../services/badge_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../data/articles.dart';
import 'article_detail_screen.dart';

/// หน้าบทความ แสดงเป็นกริด 2 คอลัมน์ การ์ดในแถวเดียวกันสูงเท่ากัน
/// ใช้เป็นแท็บใน HomeScreen จึงไม่มีปุ่มย้อนกลับ และ bottom nav ยังแสดงอยู่
class ArticlesScreen extends StatefulWidget {
  const ArticlesScreen({super.key});

  @override
  State<ArticlesScreen> createState() => _ArticlesScreenState();
}

class _ArticlesScreenState extends State<ArticlesScreen> {
  static const double _gap = 12;
  static const String _all = 'ทั้งหมด';

  String _selected = _all;

  @override
  void initState() {
    super.initState();
    ArticleReadService.instance.readIds.addListener(_onReadChanged);
    ArticleReadService.instance.load();
  }

  void _onReadChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    ArticleReadService.instance.readIds.removeListener(_onReadChanged);
    super.dispose();
  }

  /// สีการ์ดตามหมวด (พื้นหลัง, สีตัวอักษรหมวด)
  (Color, Color) _tintFor(String category) {
    switch (category) {
      case 'ทำความเข้าใจตัวเอง':
        return (AppColors.berrySoft, AppColors.berry);
      case 'ทักษะสังคม':
        return (AppColors.goldSoft, AppColors.gold);
      case 'การทำงาน':
        return (AppColors.paperSoft, AppColors.slate);
      default:
        // หมวดที่ 4 (ดูแลตัวเอง): ผสมจากสีของธีมปัจจุบัน ให้ต่างจาก 3 หมวดแรกแต่ยังอยู่ในโทนเดียวกัน
        return (
          Color.lerp(AppColors.card, AppColors.slateSoft, .45)!,
          Color.lerp(AppColors.slate, AppColors.textStrong, .35)!,
        );
    }
  }

  Widget _filterChips() {
    final categories = [
      _all,
      ...Articles.categoriesOf(ArticleReleaseService.instance.visible),
    ];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = categories[i];
          final selected = c == _selected;
          return ChoiceChip(
            label: Text(c),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) => setState(() => _selected = c),
            selectedColor: AppColors.berry,
            backgroundColor: AppColors.card,
            side: BorderSide(
              color: selected ? AppColors.berry : AppColors.paperSoft,
            ),
            labelStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.onAccent : AppColors.textStrong,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // เรียงจากใหม่ไปเก่า (ลำดับในรายการ = ลำดับที่ปล่อยบทความ)
    final released = ArticleReleaseService.instance.visible.reversed;
    final visible = _selected == _all
        ? released.toList()
        : released.where((a) => a.category == _selected).toList();

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textStrong,
        title: Text('บทความ', style: AppTextStyles.sectionHeading),
      ),
      body: Column(
        children: [
          _filterChips(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
              child: Column(
                children: [
                  for (var i = 0; i < visible.length; i += 2) ...[
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _card(context, visible[i])),
                          const SizedBox(width: _gap),
                          Expanded(
                            child: i + 1 < visible.length
                                ? _card(context, visible[i + 1])
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: _gap),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, Article article) {
    final (bg, accent) = _tintFor(article.category);
    final isRead = ArticleReadService.instance.readIds.value.contains(article.id);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          ArticleReadService.instance
              .markRead(article.id)
              .then((_) => BadgeService.instance.evaluate());
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ArticleDetailScreen(article: article),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                article.category,
                style: TextStyle(
                  fontSize: 11,
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                article.displayTitle,
                style: AppTextStyles.journalQuestion.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                article.displayExcerpt,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textStrong.withOpacity(.7),
                ),
              ),
              const Spacer(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.schedule_rounded, size: 14, color: accent),
                  const SizedBox(width: 4),
                  Text(
                    '${article.readMinutes} นาที',
                    style: TextStyle(fontSize: 11, color: accent),
                  ),
                  if (isRead) ...[
                    const Spacer(),
                    Icon(Icons.check_circle_rounded, size: 14, color: accent),
                    const SizedBox(width: 3),
                    Text(
                      'อ่านแล้ว',
                      style: TextStyle(
                          fontSize: 11,
                          color: accent,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
