import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/api/api_client.dart';
import '../../domain/entities/food_item.dart';
import '../../domain/repositories/menu_repository.dart';
import '../mappers/menu_mapper.dart';

class AwsMenuRepository implements MenuRepository {
  AwsMenuRepository(this._client);

  final ApiClient _client;
  final _menuController = StreamController<List<FoodItem>>.broadcast();
  List<FoodItem>? _cache;
  Timer? _pollTimer;

  static const _pollInterval = Duration(seconds: 8);

  @override
  Future<List<FoodItem>> fetchMenu({bool includeUnavailable = false}) async {
    if (_cache != null) {
      return _filtered(_cache!, includeUnavailable);
    }
    final items = await _loadMenuFromNetwork();
    _cache = items;
    return _filtered(items, includeUnavailable);
  }

  @override
  Stream<List<FoodItem>> watchMenu({bool includeUnavailable = false}) async* {
    yield await fetchMenu(includeUnavailable: includeUnavailable);
    _ensurePolling();
    yield* _menuController.stream.map(
      (items) => _filtered(items, includeUnavailable),
    );
  }

  @override
  Future<int> countItems() async {
    final res = await _client.getJson('/menu/count');
    return (res['count'] as num?)?.toInt() ?? 0;
  }

  Future<bool> hasItems() async => (await countItems()) > 0;

  @override
  Future<void> upsertMenuItem(FoodItem item) async {
    final payload = MenuMapper.itemToRow(item, 0);
    payload['price_options'] = [
      for (var i = 0; i < item.priceOptions.length; i++)
        MenuMapper.optionToRow(item.id, item.priceOptions[i], i),
    ];
    await _client.putJson('/menu/${Uri.encodeComponent(item.id)}', body: payload);
    _cache = null;
    await _refreshNow();
  }

  @override
  Future<void> seedMenu(List<FoodItem> items) async {
    if (items.isEmpty) return;
    final payloadItems = <Map<String, dynamic>>[
      for (var i = 0; i < items.length; i++)
        {
          ...MenuMapper.itemToRow(items[i], i),
          'price_options': [
            for (var j = 0; j < items[i].priceOptions.length; j++)
              MenuMapper.optionToRow(items[i].id, items[i].priceOptions[j], j),
          ],
        },
    ];
    await _client.postJson('/menu/seed', body: {'items': payloadItems});
    _cache = null;
    debugPrint('[MenuSeed] uploaded ${items.length} items to AWS');
  }

  List<FoodItem> _filtered(List<FoodItem> items, bool includeUnavailable) {
    if (includeUnavailable) return items;
    return items.where((item) => item.isOrderableNow).toList(growable: false);
  }

  Future<List<FoodItem>> _loadMenuFromNetwork() async {
    final res = await _client.getJson(
      '/menu',
      query: {'includeUnavailable': 'true'},
    );
    final rows = (res['items'] as List?) ?? const [];
    return [
      for (final row in rows)
        MenuMapper.itemFromRow(Map<String, dynamic>.from(row as Map)),
    ];
  }

  void _ensurePolling() {
    _pollTimer ??= Timer.periodic(_pollInterval, (_) => _refreshNow());
  }

  Future<void> _refreshNow() async {
    try {
      _cache = await _loadMenuFromNetwork();
      if (!_menuController.isClosed) {
        _menuController.add(_cache!);
      }
    } catch (error, stack) {
      debugPrint('[Menu] AWS refresh failed: $error\n$stack');
    }
  }

  void dispose() {
    _pollTimer?.cancel();
    _menuController.close();
  }
}

class LocalMenuRepository implements MenuRepository {
  LocalMenuRepository(this._items);

  List<FoodItem> _items;

  @override
  Future<List<FoodItem>> fetchMenu({bool includeUnavailable = false}) async {
    if (includeUnavailable) return List.unmodifiable(_items);
    return _items.where((i) => i.isOrderableNow).toList(growable: false);
  }

  @override
  Stream<List<FoodItem>> watchMenu({bool includeUnavailable = false}) {
    return Stream.fromFuture(fetchMenu(includeUnavailable: includeUnavailable));
  }

  @override
  Future<int> countItems() async => _items.length;

  @override
  Future<void> upsertMenuItem(FoodItem item) async {
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index >= 0) {
      _items[index] = item;
    } else {
      _items.add(item);
    }
  }

  @override
  Future<void> seedMenu(List<FoodItem> items) async {
    _items = List<FoodItem>.from(items);
  }
}

/// Offline fallback when AWS API is unavailable.
class FallbackMenuRepository implements MenuRepository {
  FallbackMenuRepository({
    required MenuRepository primary,
    required MenuRepository fallback,
  })  : _primary = primary,
        _fallback = fallback;

  final MenuRepository _primary;
  final MenuRepository _fallback;

  @override
  Future<List<FoodItem>> fetchMenu({bool includeUnavailable = false}) async {
    try {
      return await _primary.fetchMenu(includeUnavailable: includeUnavailable);
    } catch (_) {
      return _fallback.fetchMenu(includeUnavailable: includeUnavailable);
    }
  }

  @override
  Stream<List<FoodItem>> watchMenu({bool includeUnavailable = false}) async* {
    yield await _fallback.fetchMenu(includeUnavailable: includeUnavailable);
    try {
      yield* _primary.watchMenu(includeUnavailable: includeUnavailable);
    } catch (_) {
      // Already yielded local menu.
    }
  }

  @override
  Future<int> countItems() async {
    try {
      return await _primary.countItems();
    } catch (_) {
      return _fallback.countItems();
    }
  }

  @override
  Future<void> upsertMenuItem(FoodItem item) async {
    await _fallback.upsertMenuItem(item);
    try {
      await _primary.upsertMenuItem(item);
    } catch (_) {}
  }

  @override
  Future<void> seedMenu(List<FoodItem> items) async {
    try {
      await _primary.seedMenu(items);
    } catch (_) {
      await _fallback.seedMenu(items);
    }
  }
}
