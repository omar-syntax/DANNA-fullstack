import 'package:danna_app/core/models/model_helpers.dart';
import 'package:danna_app/core/models/paginated.dart';
import 'package:danna_app/core/network/api_client.dart';

import 'demo_store.dart';

class StoreRepository {
  StoreRepository(this._api);

  final ApiClient _api;

  Future<Paginated<DemoProduct>> products({String? search}) async {
    final response = await _api.get(
      '/api/mobile/products',
      query: <String, dynamic>{
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
    return Paginated<DemoProduct>.fromJson(response, DemoProduct.fromJson);
  }

  Future<Paginated<DemoOrder>> orders() async {
    final response = await _api.get('/api/mobile/orders');
    return Paginated<DemoOrder>.fromJson(response, DemoOrder.fromJson);
  }

  Future<DemoOrder> createOrder({
    required List<CartOrderLine> items,
    required String customerName,
    required String phone,
    required String address,
    String notes = '',
  }) async {
    final response = await _api.post(
      '/api/mobile/orders',
      body: <String, dynamic>{
        'items': [
          for (final item in items)
            <String, dynamic>{
              'product_id': item.productId,
              'quantity': item.quantity,
            },
        ],
        'customer_name': customerName,
        'customer_phone': phone,
        'delivery_address': address,
        if (notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
    return DemoOrder.fromJson(jsonMap(response)['data']);
  }
}

class CartOrderLine {
  const CartOrderLine({required this.productId, required this.quantity});

  final int productId;
  final int quantity;
}
