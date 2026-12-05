import 'model_helpers.dart';

/// A single page of API results.
///
/// Handles both pagination envelopes returned by the backend:
/// `{"current_page":1,"data":[...],...}` and
/// `{"data":{"current_page":1,"data":[...],...}}`, plus a bare list.
class Paginated<T> {
  final List<T> items;
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  const Paginated({
    this.items = const [],
    this.currentPage = 1,
    this.perPage = 0,
    this.total = 0,
    this.lastPage = 1,
  });

  bool get hasMore => currentPage < lastPage;

  factory Paginated.fromJson(
    dynamic json,
    T Function(Map<String, dynamic> json) itemFactory,
  ) {
    final Map<String, dynamic> envelope;
    dynamic rawItems;

    if (json is List) {
      envelope = const <String, dynamic>{};
      rawItems = json;
    } else {
      final map = jsonMap(json);
      final data = map['data'];
      if (data is Map) {
        // Nested envelope: {"data": {"current_page": 1, "data": [...]}}
        envelope = jsonMap(data);
        rawItems = envelope['data'] ?? envelope['items'] ?? envelope['results'];
      } else if (data is List) {
        // Flat envelope: {"current_page": 1, "data": [...]}
        envelope = map;
        rawItems = data;
      } else {
        envelope = map;
        rawItems = map['items'] ?? map['results'];
      }
    }

    final parsed = jsonMapList(rawItems)
        .map(itemFactory)
        .toList(growable: false);
    final count = parsed.length;
    final page = jsonInt(envelope['current_page'], 1);
    final per = jsonInt(envelope['per_page'], count);
    final all = jsonInt(envelope['total'], count);
    var last = jsonInt(envelope['last_page'], 0);
    if (last <= 0) {
      last = per > 0 ? ((all + per - 1) / per).ceil() : 1;
      if (last < 1) last = 1;
    }

    return Paginated<T>(
      items: parsed,
      currentPage: page < 1 ? 1 : page,
      perPage: per < 0 ? 0 : per,
      total: all < 0 ? 0 : all,
      lastPage: last,
    );
  }

  /// Serializes this page for the local stale-while-revalidate cache.
  Map<String, dynamic> toJson(Map<String, dynamic> Function(T item) writer) =>
      <String, dynamic>{
        'current_page': currentPage,
        'per_page': perPage,
        'total': total,
        'last_page': lastPage,
        'data': items.map(writer).toList(growable: false),
      };
}
