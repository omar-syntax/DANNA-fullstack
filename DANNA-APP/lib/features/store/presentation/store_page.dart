// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/danna_image.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/premium_surface.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_store.dart';
import 'store_providers.dart';
import 'store_widgets.dart';

class StorePage extends ConsumerStatefulWidget {
  const StorePage({super.key});

  @override
  ConsumerState<StorePage> createState() => _StorePageState();
}

class _StorePageState extends ConsumerState<StorePage> {
  final TextEditingController _search = TextEditingController();
  StoreCategory? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _search.clear();
    setState(() => _category = null);
  }

  bool _matches(DemoProduct product, String query, AppLocalizations l10n) {
    if (query.isEmpty) return true;
    final needle = query.toLowerCase();
    return <String>[
      product.name.en,
      product.name.ar,
      storeCategoryLabel(l10n, product.category),
    ].any((value) => value.toLowerCase().contains(needle));
  }

  void _addToCart(DemoProduct product, AppLocalizations l10n, bool isArabic) {
    ref.read(cartProvider.notifier).add(product.id);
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
    final productsAsync = ref.watch(storeCatalogProvider);
    final products = productsAsync.value ?? const <DemoProduct>[];
    final query = _search.text.trim();
    final filtered = products
        .where((product) {
          final matchesCategory =
              _category == null || product.category == _category;
          return matchesCategory && _matches(product, query, l10n);
        })
        .toList(growable: false);
    final cartCount = cartQuantity(ref.watch(cartProvider));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                MediaQuery.paddingOf(context).bottom + AppSpacing.xl,
              ),
              children: <Widget>[
                _StoreHeader(
                  showBack: context.canPop(),
                  onBack: () => context.pop(),
                  cartCount: cartCount,
                  onOpenCart: () => context.push('/store/cart'),
                ),
                const SizedBox(height: AppSpacing.md),
                _StoreBanner(title: storeBannerTitle.resolve(isArabic)),
                const SizedBox(height: AppSpacing.md),
                _SearchField(
                  controller: _search,
                  hint: l10n.storeSearchHint,
                  onChanged: (_) => setState(() {}),
                  onClear: _search.text.isEmpty
                      ? null
                      : () => setState(_search.clear),
                ),
                const SizedBox(height: AppSpacing.sm),
                _CategoryChips(
                  selected: _category,
                  onSelected: (value) => setState(() => _category = value),
                  l10n: l10n,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (productsAsync.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.xxl),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (productsAsync.hasError)
                  ErrorView(
                    message: l10n.errorGeneric,
                    retryLabel: l10n.retry,
                    onRetry: () => ref.invalidate(storeCatalogProvider),
                  )
                else if (filtered.isEmpty)
                  EmptyView(
                    icon: Icons.shopping_bag_outlined,
                    title: l10n.storeSearchNoResults,
                    message: l10n.storeSearchNoResultsBody,
                    action: SecondaryButton(
                      label: l10n.storeClearFilters,
                      icon: Icons.filter_alt_off_rounded,
                      onPressed: _clearFilters,
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 700 ? 3 : 2;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: AppSpacing.md,
                          crossAxisSpacing: AppSpacing.md,
                          mainAxisExtent: 248,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final product = filtered[index];
                          return _ProductCard(
                            product: product,
                            isArabic: isArabic,
                            l10n: l10n,
                            onTap: () =>
                                context.push('/store/product/${product.id}'),
                            onAdd: () => _addToCart(product, l10n, isArabic),
                          );
                        },
                      );
                    },
                  ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: TextButton.icon(
                    onPressed: () => context.push('/store/orders'),
                    icon: const Icon(Icons.receipt_long_outlined, size: 18),
                    label: Text(l10n.storeViewOrders),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StoreHeader extends StatelessWidget {
  const _StoreHeader({
    required this.cartCount,
    required this.onOpenCart,
    this.showBack = false,
    this.onBack,
  });

  final int cartCount;
  final VoidCallback onOpenCart;
  final bool showBack;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (showBack && onBack != null) ...<Widget>[
          GlassIconButton(
            icon: rtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
            tooltip: l10n.back,
            onPressed: onBack!,
          ),
          const SizedBox(width: AppSpacing.md),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.storeTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.storeDemoSubtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        _CartButton(count: cartCount, onPressed: onOpenCart),
      ],
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: Container(
              width: AppSpacing.touchTarget,
              height: AppSpacing.touchTarget,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: AppColors.border),
                boxShadow: AppDecorations.softShadow,
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                color: AppColors.navy,
                semanticLabel: l10n.storeCart,
              ),
            ),
          ),
        ),
        if (count > 0)
          PositionedDirectional(
            top: -5,
            end: -5,
            child: Container(
              constraints: const BoxConstraints(minWidth: 20),
              height: 20,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.gold,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                maxLines: 1,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StoreBanner extends StatelessWidget {
  const _StoreBanner({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppDecorations.floatingShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset(
              'assets/images/reference_store_banner.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(
                color: AppColors.navySoft,
                child: Icon(
                  Icons.shopping_bag_outlined,
                  color: AppColors.navy,
                  size: 40,
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: <Color>[
                    AppColors.navy.withValues(alpha: 0.9),
                    AppColors.primary.withValues(alpha: 0.45),
                    Colors.transparent,
                  ],
                  stops: const <double>[0, 0.7, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 230),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            10,
                            3,
                            10,
                            3,
                          ),
                          child: Text(
                            l10n.storeDemoSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontSize: 20,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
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

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: onClear == null
            ? null
            : IconButton(
                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.selected,
    required this.onSelected,
    required this.l10n,
  });

  final StoreCategory? selected;
  final ValueChanged<StoreCategory?> onSelected;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final options = <(StoreCategory?, String)>[
      (null, l10n.storeCategoryAll),
      (StoreCategory.clothing, l10n.storeCategoryClothing),
      (StoreCategory.feeding, l10n.storeCategoryFeeding),
      (StoreCategory.care, l10n.storeCategoryCare),
      (StoreCategory.hygiene, l10n.storeCategoryHygiene),
      (StoreCategory.sleeping, l10n.storeCategorySleeping),
      (StoreCategory.toys, l10n.storeCategoryToys),
      (StoreCategory.essentials, l10n.storeCategoryEssentials),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final option in options)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: ChoiceChip(
                label: Text(option.$2),
                selected: selected == option.$1,
                showCheckmark: false,
                selectedColor: AppColors.primarySoft,
                side: BorderSide(
                  color: selected == option.$1
                      ? AppColors.primary.withValues(alpha: 0.35)
                      : AppColors.border,
                ),
                labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected == option.$1
                      ? AppColors.primaryDeep
                      : AppColors.onSurfaceMuted,
                  fontWeight: selected == option.$1
                      ? FontWeight.w700
                      : FontWeight.w600,
                ),
                onSelected: (_) => onSelected(option.$1),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.isArabic,
    required this.l10n,
    required this.onTap,
    required this.onAdd,
  });

  final DemoProduct product;
  final bool isArabic;
  final AppLocalizations l10n;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = product.name.resolve(isArabic);
    return PremiumPressable(
      borderRadius: AppSpacing.radiusLg,
      onTap: onTap,
      child: PremiumSurface(
        radius: AppSpacing.radiusLg,
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              height: 108,
              child: DannaImage(
                networkUrl: product.imageUrl,
                semanticLabel: name,
                borderRadius: AppSpacing.radiusMd,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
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
              storeCategoryLabel(l10n, product.category),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.onSurfaceMuted,
              ),
            ),
            const Spacer(),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    storePriceLabel(l10n, product.price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Material(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    onTap: onAdd,
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: Icon(
                        Icons.add_rounded,
                        size: 18,
                        color: Colors.white,
                        semanticLabel: l10n.storeAddToCart,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
