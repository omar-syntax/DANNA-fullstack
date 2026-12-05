// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/danna_image.dart';
import '../../../core/widgets/premium_surface.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_store.dart';
import 'store_providers.dart';
import 'store_widgets.dart';

class ProductDetailPage extends ConsumerStatefulWidget {
  const ProductDetailPage({super.key, required this.productId});

  final int productId;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  int _quantity = 1;

  void _addToCart(DemoProduct product, AppLocalizations l10n, bool isArabic) {
    ref.read(cartProvider.notifier).add(product.id, quantity: _quantity);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${l10n.storeAddedToCart} · ${product.name.resolve(isArabic)}',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final products = ref.watch(storeCatalogProvider).value ??
        const <DemoProduct>[];
    final product = productById(products, widget.productId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            AppPageHeader(
              title: l10n.storeProductDetails,
              fallbackLocation: '/store',
            ),
            Expanded(
              child: product == null
                  ? EmptyView(
                      icon: Icons.shopping_bag_outlined,
                      title: l10n.storeProductNotFound,
                      message: l10n.storeProductNotFoundBody,
                      action: SecondaryButton(
                        label: l10n.storeBrowseStore,
                        onPressed: () => context.go('/store'),
                      ),
                    )
                  : Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: ListView(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            AppSpacing.lg,
                            AppSpacing.xs,
                            AppSpacing.lg,
                            AppSpacing.xxl,
                          ),
                          children: <Widget>[
                            AspectRatio(
                              aspectRatio: 1.25,
                              child: DannaImage(
                                networkUrl: product.imageUrl,
                                semanticLabel: product.name.resolve(isArabic),
                                borderRadius: AppSpacing.radiusXl,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Row(
                              children: <Widget>[
                                Flexible(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusPill,
                                      ),
                                    ),
                                    child: Padding(
                                      padding:
                                          const EdgeInsetsDirectional.fromSTEB(
                                            10,
                                            4,
                                            10,
                                            4,
                                          ),
                                      child: Text(
                                        storeCategoryLabel(
                                          l10n,
                                          product.category,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: AppColors.primaryDeep,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              product.name.resolve(isArabic),
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: AppColors.navy,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              storePriceLabel(l10n, product.price),
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              product.description.resolve(isArabic),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.gray700,
                                    height: 1.55,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            PremiumSurface(
                              radius: AppSpacing.radiusLg,
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  for (
                                    var i = 0;
                                    i < product.highlights.length;
                                    i++
                                  ) ...<Widget>[
                                    if (i > 0)
                                      const SizedBox(height: AppSpacing.sm),
                                    _HighlightRow(
                                      text: product.highlights[i].resolve(
                                        isArabic,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    l10n.storeQuantity,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color: AppColors.navy,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                QuantityStepper(
                                  value: _quantity,
                                  onIncrement: () =>
                                      setState(() => _quantity++),
                                  onDecrement: () => setState(() {
                                    if (_quantity > 1) _quantity--;
                                  }),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            if (product != null)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: const Border(
                    top: BorderSide(color: AppColors.border),
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final narrow = constraints.maxWidth < 320;
                      return PrimaryButton(
                        label: l10n.storeAddToCart,
                        icon: narrow ? null : Icons.shopping_bag_outlined,
                        onPressed: () => _addToCart(product, l10n, isArabic),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HighlightRow extends StatelessWidget {
  const _HighlightRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Icon(
          Icons.check_circle_outline_rounded,
          size: 17,
          color: AppColors.primary,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.gray700, height: 1.4),
          ),
        ),
      ],
    );
  }
}
