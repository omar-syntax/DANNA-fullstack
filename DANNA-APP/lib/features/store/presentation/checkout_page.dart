// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_fields.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/premium_surface.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_store.dart';
import '../data/store_repository.dart';
import 'store_providers.dart';
import 'store_widgets.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _required(String? value, AppLocalizations l10n) =>
      value == null || value.trim().isEmpty ? l10n.errorValidation : null;

  Future<void> _placeOrder(AppLocalizations l10n) async {
    if (!_formKey.currentState!.validate()) return;
    final lines = ref.read(cartProvider);
    if (lines.isEmpty) return;

    setState(() => _submitting = true);
    late final DemoOrder order;
    try {
      order = await ref.read(storeRepositoryProvider).createOrder(
        items: [
          for (final line in lines)
            CartOrderLine(productId: line.productId, quantity: line.quantity),
        ],
        customerName: _name.text.trim(),
        phone: _phone.text.trim(),
        address: _address.text.trim(),
        notes: _notes.text.trim(),
      );
    } on Object {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
      return;
    }
    ref.invalidate(ordersProvider);
    ref.read(cartProvider.notifier).clear();
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.storeOrderPlaced),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.storeOrderPlacedBody),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.storeOrderReference(order.reference),
              style: Theme.of(dialogContext).textTheme.titleSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.storeViewOrders),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    context.go('/store/orders');
  }

  @override
  Widget build(BuildContext context) {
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
              title: l10n.storeCheckoutTitle,
              fallbackLocation: '/store/cart',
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
                        child: Form(
                          key: _formKey,
                          child: ListView(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              AppSpacing.lg,
                              AppSpacing.xs,
                              AppSpacing.lg,
                              AppSpacing.xxl,
                            ),
                            children: <Widget>[
                              PremiumSurface(
                                radius: AppSpacing.radiusLg,
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    AppTextField(
                                      controller: _name,
                                      label: l10n.storeCustomerName,
                                      prefixIcon: Icons.person_outline_rounded,
                                      capitalization: TextCapitalization.words,
                                      validator: (value) =>
                                          _required(value, l10n),
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    AppTextField(
                                      controller: _phone,
                                      label: l10n.storePhone,
                                      prefixIcon: Icons.call_outlined,
                                      keyboardType: TextInputType.phone,
                                      validator: (value) =>
                                          _required(value, l10n),
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    AppTextField(
                                      controller: _address,
                                      label: l10n.storeAddress,
                                      prefixIcon: Icons.location_on_outlined,
                                      maxLines: 2,
                                      capitalization: TextCapitalization.words,
                                      validator: (value) =>
                                          _required(value, l10n),
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    AppTextField(
                                      controller: _notes,
                                      label: l10n.storeNotes,
                                      prefixIcon: Icons.notes_rounded,
                                      maxLines: 2,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _OrderSummary(
                                entries: entries,
                                subtotal: subtotal,
                                isArabic: isArabic,
                                l10n: l10n,
                              ),
                            ],
                          ),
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
                    label: l10n.storePlaceOrder,
                    icon: Icons.check_circle_outline_rounded,
                    loading: _submitting,
                    onPressed: _submitting ? null : () => _placeOrder(l10n),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({
    required this.entries,
    required this.subtotal,
    required this.isArabic,
    required this.l10n,
  });

  final List<({CartLine line, DemoProduct product})> entries;
  final double subtotal;
  final bool isArabic;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PremiumSurface(
      radius: AppSpacing.radiusLg,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.storeOrderSummary,
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final entry in entries) ...<Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${entry.product.name.resolve(isArabic)} × '
                    '${entry.line.quantity}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.gray700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  storePriceLabel(
                    l10n,
                    entry.product.price * entry.line.quantity,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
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
