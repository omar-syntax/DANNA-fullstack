// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/premium_surface.dart';

class HealthLibraryPage extends StatelessWidget {
  const HealthLibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final items = <Map<String, String>>[
      {
        'title': ar ? 'الرعاية المبكرة للمولود' : 'Early newborn care',
        'body': ar
            ? 'دليل أساسي للتغذية والنوم والتنبيه المبكر.'
            : 'A basic guide to feeding, sleep and early warning signs.',
      },
      {
        'title': ar
            ? 'علامات تحتاج مراجعة طبيب'
            : 'Signs that need medical review',
        'body': ar
            ? 'تعرفي على العلامات التي تستدعي التواصل مع المختص.'
            : 'Learn which signs require professional contact.',
      },
      {
        'title': ar ? 'التغذية الطبيعية' : 'Breastfeeding',
        'body': ar
            ? 'نصائح آمنة للرضاعة الطبيعية المبكرة.'
            : 'Safe tips for early breastfeeding.',
      },
    ];
    return Scaffold(
      appBar: AppBar(title: Text(ar ? 'المكتبة الصحية' : 'Health Library')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          for (final item in items) ...[
            PremiumSurface(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppColors.goldSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          item['title']!,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['body']!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}
