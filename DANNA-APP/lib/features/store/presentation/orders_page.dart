// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/premium_surface.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_store.dart';
import 'store_providers.dart';
import 'store_widgets.dart';

class OrdersPage extends ConsumerWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ordersAsync = ref.watch(ordersProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            AppPageHeader(
              title: l10n.storeOrdersTitle,
              fallbackLocation: '/store',
            ),
            Expanded(
              child: ordersAsync.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ordersAsync.hasError
                      ? ErrorView(
                          message: l10n.errorGeneric,
                          retryLabel: l10n.retry,
                          onRetry: () => ref.invalidate(ordersProvider),
                        )
                      : ordersAsync.value!.isEmpty
                          ? EmptyView(
                              icon: Icons.receipt_long_outlined,
                              title: l10n.storeOrdersEmpty,
                              message: l10n.storeOrdersEmptyBody,
                              action: PrimaryButton(
                                label: l10n.storeContinueShopping,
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
                                    for (final order in ordersAsync.value!) ...<Widget>[
                                      _OrderCard(order: order, l10n: l10n),
                                      const SizedBox(height: AppSpacing.md),
                                    ],
                                  ],
                                ),
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.l10n,
  });

  final DemoOrder order;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(order.placedAt);
    return PremiumSurface(
      radius: AppSpacing.radiusLg,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.storeOrderReference(order.reference),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      date,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 10, 4),
                  child: Text(
                    order.status.replaceAll('_', ' '),
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: const Color(0xFFA47714),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final item in order.items) ...<Widget>[
            _OrderItemRow(item: item, l10n: l10n),
            const SizedBox(height: AppSpacing.xs),
          ],
          const Divider(height: AppSpacing.lg, color: AppColors.border),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.storeItemsCount(order.quantity),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ),
              Text(
                storePriceLabel(l10n, order.total),
                style: theme.textTheme.titleSmall?.copyWith(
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

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({
    required this.item,
    required this.l10n,
  });

  final DemoOrderItem item;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final name = item.productName;
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            '$name × ${item.quantity}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.gray700),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          storePriceLabel(l10n, item.lineTotal),
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
