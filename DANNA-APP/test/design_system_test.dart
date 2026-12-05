// ignore_for_file: deprecated_member_use
import 'package:danna_app/core/theme/app_colors.dart';
import 'package:danna_app/core/theme/app_motion.dart';
import 'package:danna_app/core/theme/app_spacing.dart';
import 'package:danna_app/core/theme/app_theme.dart';
import 'package:danna_app/core/widgets/animated_brand_gradient.dart';
import 'package:danna_app/core/widgets/app_buttons.dart';
import 'package:danna_app/core/widgets/danna_image.dart';
import 'package:danna_app/core/widgets/premium_content_cards.dart';
import 'package:danna_app/core/widgets/premium_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DANNA motion has reduced-motion aware durations', () {
    expect(AppMotion.instant.inMilliseconds, 80);
    expect(AppMotion.micro.inMilliseconds, 160);
    expect(AppMotion.standard.inMilliseconds, 280);
  });

  test('brand palette uses the approved DANNA colors', () {
    expect(AppColors.navy, const Color(0xFF102F50));
    expect(AppColors.primary, const Color(0xFF078B8B));
    expect(AppColors.primaryMint, const Color(0xFF58C7D5));
    expect(AppColors.gold, const Color(0xFFF4C66A));
  });

  test('Arabic theme avoids Latin tracking on headings and labels', () {
    final theme = AppTheme.light(const Locale('ar'));

    expect(theme.textTheme.headlineSmall?.letterSpacing, 0);
    expect(theme.textTheme.labelSmall?.letterSpacing, 0);
  });

  testWidgets('animated brand gradient respects reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: const MaterialApp(
          home: Scaffold(body: AnimatedBrandGradient(child: Text('DANNA'))),
        ),
      ),
    );

    expect(find.byType(AnimatedBrandGradient), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('primary button applies the shared brand gradient', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PrimaryButton(label: 'Continue', onPressed: () {}),
          ),
        ),
      ),
    );

    final decoration = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.byType(FilledButton),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(decoration.decoration, isA<BoxDecoration>());
    expect((decoration.decoration as BoxDecoration).gradient, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('premium surfaces and cards support RTL', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: <Widget>[
                  const PremiumSurface(child: Text('سطح أساسي')),
                  const SizedBox(height: AppSpacing.lg),
                  const HospitalFeatureCard(
                    title: 'مستشفى تجريبي',
                    location: 'القاهرة',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const DoctorFeatureCard(
                    name: 'طبيبة موثقة',
                    specialty: 'طب حديثي الولادة',
                    verified: true,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const ProductFeatureCard(title: 'منتج تجريبي'),
                  const SizedBox(height: AppSpacing.lg),
                  const ArticleFeatureCard(title: 'مقال تجريبي'),
                  const SizedBox(height: AppSpacing.lg),
                  const CommunityPostCard(
                    author: 'ولاء',
                    body: 'مشاركة مجتمعية',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    expect(find.byType(PremiumSurface), findsWidgets);
    expect(find.text('سطح أساسي'), findsOneWidget);
    expect(find.text('مستشفى تجريبي'), findsOneWidget);
  });

  testWidgets('DannaImage shows a controlled fallback', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MaterialApp(
          home: Scaffold(
            body: DannaImage(
              semanticLabel: 'Image unavailable',
              borderRadius: AppSpacing.radiusMd,
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
  });
}
