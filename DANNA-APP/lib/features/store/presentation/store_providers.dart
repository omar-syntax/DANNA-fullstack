import 'package:danna_app/core/providers/core_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_store.dart';
import '../data/store_repository.dart';

class CartLine {
  const CartLine({required this.productId, required this.quantity});

  final int productId;
  final int quantity;

  CartLine copyWith({int? quantity}) =>
      CartLine(productId: productId, quantity: quantity ?? this.quantity);
}

class CartNotifier extends Notifier<List<CartLine>> {
  @override
  List<CartLine> build() => const <CartLine>[];

  void add(int productId, {int quantity = 1}) {
    if (quantity <= 0) return;
    final index = state.indexWhere((line) => line.productId == productId);
    if (index == -1) {
      state = <CartLine>[
        ...state,
        CartLine(productId: productId, quantity: quantity),
      ];
      return;
    }
    final updated = <CartLine>[...state];
    final line = updated[index];
    updated[index] = line.copyWith(quantity: line.quantity + quantity);
    state = updated;
  }

  void increment(int productId) => add(productId);

  void decrement(int productId) {
    final index = state.indexWhere((line) => line.productId == productId);
    if (index == -1) return;
    final line = state[index];
    if (line.quantity <= 1) {
      remove(productId);
      return;
    }
    final updated = <CartLine>[...state];
    updated[index] = line.copyWith(quantity: line.quantity - 1);
    state = updated;
  }

  void remove(int productId) {
    state = state
        .where((line) => line.productId != productId)
        .toList(growable: false);
  }

  void clear() => state = const <CartLine>[];
}

final cartProvider = NotifierProvider<CartNotifier, List<CartLine>>(
  CartNotifier.new,
);

final storeRepositoryProvider = Provider<StoreRepository>((ref) {
  return StoreRepository(ref.watch(apiClientProvider));
});

final storeCatalogProvider = FutureProvider<List<DemoProduct>>((ref) async {
  final page = await ref.watch(storeRepositoryProvider).products();
  return page.items;
});

final ordersProvider = FutureProvider<List<DemoOrder>>((ref) async {
  final page = await ref.watch(storeRepositoryProvider).orders();
  return page.items;
});

int cartQuantity(List<CartLine> lines) =>
    lines.fold<int>(0, (total, line) => total + line.quantity);

DemoProduct? productById(List<DemoProduct> products, int id) {
  for (final product in products) {
    if (product.id == id) return product;
  }
  return null;
}

double cartSubtotal(List<CartLine> lines, List<DemoProduct> products) {
  return lines.fold<double>(0, (total, line) {
    final product = productById(products, line.productId);
    return total + (product?.price ?? 0) * line.quantity;
  });
}
