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
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/premium_surface.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_store.dart';
import 'store_providers.dart';
import 'store_widgets.dart';

class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final products = ref.watch(storeCatalogProvider).value ??
        const <DemoProduct>[];
    final lines = ref.watch(cartProvider);
    final entries = <({CartLine line, DemoProduct product})>[
      for (final line in lines)
        if (productById(products, line.productId) != null)
          (line: line, product: productById(products, line.productId)!),
    ];
    final subtotal = cartSubtotal(lines, products);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            AppPageHeader(
              title: l10n.storeCart,
              fallbackLocation: '/store',
              trailing: entries.isEmpty
                  ? null
                  : GlassIconButton(
                      icon: Icons.delete_outline_rounded,
                      tooltip: l10n.storeClearCart,
                      onPressed: () => ref.read(cartProvider.notifier).clear(),
                    ),
            ),
            Expanded(
              child: entries.isEmpty
                  ? EmptyView(
                      icon: Icons.shopping_bag_outlined,
                      title: l10n.storeCartEmpty,
                      message: l10n.storeCartEmptyBody,
                      action: PrimaryButton(
                        label: l10n.storeBrowseStore,
                        icon: Icons.storefront_outlined,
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
                            for (final entry in entries) ...<Widget>[
                              _CartLineCard(
                                line: entry.line,
                                product: entry.product,
                                isArabic: isArabic,
                                l10n: l10n,
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            const SizedBox(height: AppSpacing.xs),
                            _SummaryCard(
                              subtotal: subtotal,
                              itemCount: cartQuantity(lines),
                              l10n: l10n,
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            if (entries.isNotEmpty)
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
                  child: PrimaryButton(
                    label: l10n.storeCheckout,
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => context.push('/store/checkout'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CartLineCard extends ConsumerWidget {
  const _CartLineCard({
    required this.line,
    required this.product,
    required this.isArabic,
    required this.l10n,
  });

  final CartLine line;
  final DemoProduct product;
  final bool isArabic;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final name = product.name.resolve(isArabic);
    return PremiumSurface(
      radius: AppSpacing.radiusLg,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 56,
            height: 56,
            child: DannaImage(
              networkUrl: product.imageUrl,
              semanticLabel: name,
              borderRadius: AppSpacing.radiusSm,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  storePriceLabel(l10n, product.price),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    QuantityStepper(
                      value: line.quantity,
                      compact: true,
                      onIncrement: () =>
                          ref.read(cartProvider.notifier).increment(product.id),
                      onDecrement: () =>
                          ref.read(cartProvider.notifier).decrement(product.id),
                    ),
                    const Spacer(),
                    Text(
                      storePriceLabel(l10n, product.price * line.quantity),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            constraints: const BoxConstraints.tightFor(width: 32, height: 32),
            padding: EdgeInsets.zero,
            tooltip: l10n.storeRemove,
            onPressed: () => ref.read(cartProvider.notifier).remove(product.id),
            icon: const Icon(
              Icons.close_rounded,
              size: 18,
              color: AppColors.gray400,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.subtotal,
    required this.itemCount,
    required this.l10n,
  });

  final double subtotal;
  final int itemCount;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PremiumSurface(
      radius: AppSpacing.radiusLg,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.storeSubtotal,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ),
              Text(
                l10n.storeItemsCount(itemCount),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.storeOrderTotal,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                storePriceLabel(l10n, subtotal),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
