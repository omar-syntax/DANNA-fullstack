import 'package:danna_app/core/models/model_helpers.dart';

class StoreText {
  const StoreText({required this.en, required this.ar});

  final String en;
  final String ar;

  String resolve(bool isArabic) => isArabic ? ar : en;
}

enum StoreCategory {
  clothing,
  feeding,
  care,
  hygiene,
  sleeping,
  toys,
  essentials,
  other,
}

class DemoProduct {
  const DemoProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.highlights,
    this.stockQuantity = 0,
  });

  final int id;
  final StoreText name;
  final StoreText description;
  final StoreCategory category;
  final double price;
  final String imageUrl;
  final List<StoreText> highlights;
  final int stockQuantity;

  factory DemoProduct.fromJson(Map<String, dynamic> json) {
    final categoryName = (json['category'] is Map
            ? (json['category'] as Map)['name']
            : null)
        ?.toString()
        .toLowerCase();
    final category = switch (categoryName) {
      'clothing' => StoreCategory.clothing,
      'feeding' => StoreCategory.feeding,
      'care' => StoreCategory.care,
      'hygiene' => StoreCategory.hygiene,
      'sleeping' => StoreCategory.sleeping,
      'toys' => StoreCategory.toys,
      'essentials' => StoreCategory.essentials,
      _ => StoreCategory.other,
    };
    final name = jsonString(json['name']);
    final description = jsonString(json['description']);

    return DemoProduct(
      id: jsonId(json['id']) ?? 0,
      name: StoreText(en: name, ar: name),
      description: StoreText(en: description, ar: description),
      category: category,
      price: jsonDouble(json['price']),
      imageUrl: jsonString(json['image_url']),
      highlights: const <StoreText>[],
      stockQuantity: jsonInt(json['stock_quantity']),
    );
  }
}

const StoreText storeBannerTitle = StoreText(
  en: 'Newborn essentials\nAvailable from DANNA',
  ar: 'أساسيات المولود\nمتاحة من DANNA',
);

class DemoOrderItem {
  const DemoOrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  final int productId;
  final String productName;
  final int quantity;
  final double unitPrice;

  double get lineTotal => unitPrice * quantity;

  factory DemoOrderItem.fromJson(Map<String, dynamic> json) => DemoOrderItem(
    productId: jsonId(json['product_id']) ?? 0,
    productName: jsonString(json['product_name']),
    quantity: jsonInt(json['quantity']),
    unitPrice: jsonDouble(json['unit_price']),
  );
}

class DemoOrder {
  const DemoOrder({
    required this.reference,
    required this.placedAt,
    required this.items,
    required this.total,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.notes,
    required this.status,
  });

  final String reference;
  final DateTime placedAt;
  final List<DemoOrderItem> items;
  final double total;
  final String customerName;
  final String phone;
  final String address;
  final String notes;
  final String status;

  int get quantity => items.fold<int>(0, (sum, item) => sum + item.quantity);

  factory DemoOrder.fromJson(Map<String, dynamic> json) => DemoOrder(
    reference: jsonString(json['order_reference']),
    placedAt: jsonDate(json['created_at']) ?? DateTime.now(),
    items: jsonMapList(json['items']).map(DemoOrderItem.fromJson).toList(),
    total: jsonDouble(json['total']),
    customerName: jsonString(json['customer_name']),
    phone: jsonString(json['customer_phone']),
    address: jsonString(json['delivery_address']),
    notes: jsonString(json['notes']),
    status: jsonString(json['status']),
  );
}
