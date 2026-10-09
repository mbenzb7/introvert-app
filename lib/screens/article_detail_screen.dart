import 'package:flutter/material.dart' hide Text;
import '../l10n/app_lang.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../data/articles.dart';

class ArticleDetailScreen extends StatelessWidget {
  final Article article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        elevation: 0,
        foregroundColor: AppColors.textStrong,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr(article.category).toUpperCase(), style: AppTextStyles.eyebrow),
            const SizedBox(height: 8),
            Text(article.displayTitle, style: AppTextStyles.greeting),
            const SizedBox(height: 6),
            Text('อ่านประมาณ ${article.readMinutes} นาที', style: AppTextStyles.body),
            const SizedBox(height: 22),
            Text(
              article.displayBody,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textStrong,
                fontSize: 15,
                height: 1.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
