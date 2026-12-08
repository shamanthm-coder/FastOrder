import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/food_item.dart';
import '../../domain/repositories/menu_repository.dart';
import '../mappers/menu_mapper.dart';

class SupabaseMenuRepository implements MenuRepository {
  SupabaseMenuRepository(this._client);

  final SupabaseClient _client;

  RealtimeChannel? _channel;
  final _menuController = StreamController<List<FoodItem>>.broadcast();
  List<FoodItem>? _cache;
  Timer? _emitDebounce;
  bool _isSeeding = false;

  static const _menuSelect = '*, price_options(*)';
  static const _batchSize = 80;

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
    await _ensureChannel(includeUnavailable: includeUnavailable);
    yield* _menuController.stream.map(
      (items) => _filtered(items, includeUnavailable),
    );
  }

  @override
  Future<int> countItems() async {
    if (!await hasItems()) return 0;
    final rows = await _client.from('menu_items').select('id');
    return (rows as List).length;
  }

  /// Fast empty check without loading the full menu.
  Future<bool> hasItems() async {
    final row = await _client
        .from('menu_items')
        .select('id')
        .limit(1)
        .maybeSingle();
    return row != null;
  }

  @override
  Future<void> upsertMenuItem(FoodItem item) async {
    await _client.from('menu_items').upsert(
      MenuMapper.itemToRow(item, 0),
      onConflict: 'id',
    );
    await _client.from('price_options').delete().eq('menu_item_id', item.id);
    if (item.priceOptions.isNotEmpty) {
      await _client.from('price_options').insert([
        for (var i = 0; i < item.priceOptions.length; i++)
          MenuMapper.optionToRow(item.id, item.priceOptions[i], i),
      ]);
    }
    _cache = null;
    await _emitNow(includeUnavailable: true);
  }

  @override
  Future<void> seedMenu(List<FoodItem> items) async {
    if (items.isEmpty) return;
    _isSeeding = true;
    try {
      final itemRows = <Map<String, dynamic>>[
        for (var i = 0; i < items.length; i++) MenuMapper.itemToRow(items[i], i),
      ];
      for (var i = 0; i < itemRows.length; i += _batchSize) {
        final end = (i + _batchSize > itemRows.length) ? itemRows.length : i + _batchSize;
        await _client.from('menu_items').upsert(
          itemRows.sublist(i, end),
          onConflict: 'id',
        );
      }

      final optionRows = <Map<String, dynamic>>[];
      for (final item in items) {
        for (var j = 0; j < item.priceOptions.length; j++) {
          optionRows.add(MenuMapper.optionToRow(item.id, item.priceOptions[j], j));
        }
      }
      for (var i = 0; i < optionRows.length; i += _batchSize) {
        final end =
            (i + _batchSize > optionRows.length) ? optionRows.length : i + _batchSize;
        await _client.from('price_options').insert(optionRows.sublist(i, end));
      }

      _cache = null;
      debugPrint('[MenuSeed] uploaded ${items.length} items');
    } finally {
      _isSeeding = false;
    }
  }

  List<FoodItem> _filtered(List<FoodItem> items, bool includeUnavailable) {
    if (includeUnavailable) return items;
    return items.where((item) => item.isOrderableNow).toList(growable: false);
  }

  Future<List<FoodItem>> _loadMenuFromNetwork() async {
    final rows = await _client
        .from('menu_items')
        .select(_menuSelect)
        .order('sort_order', ascending: true);
    return [
      for (final row in rows as List)
        MenuMapper.itemFromRow(Map<String, dynamic>.from(row as Map)),
    ];
  }

  Future<void> _ensureChannel({required bool includeUnavailable}) async {
    if (_channel != null) return;
    _channel = _client
        .channel('public:menu')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'menu_items',
          callback: (_) => _scheduleEmit(includeUnavailable: includeUnavailable),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'price_options',
          callback: (_) => _scheduleEmit(includeUnavailable: includeUnavailable),
        )
        .subscribe();
  }

  void _scheduleEmit({required bool includeUnavailable}) {
    if (_isSeeding) return;
    _emitDebounce?.cancel();
    _emitDebounce = Timer(const Duration(milliseconds: 400), () {
      _emitNow(includeUnavailable: includeUnavailable);
    });
  }

  Future<void> _emitNow({required bool includeUnavailable}) async {
    try {
      _cache = await _loadMenuFromNetwork();
      if (!_menuController.isClosed) {
        _menuController.add(_cache!);
      }
    } catch (error, stack) {
      debugPrint('[Menu] realtime refresh failed: $error\n$stack');
    }
  }

  void dispose() {
    _emitDebounce?.cancel();
    _channel?.unsubscribe();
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

/// Offline fallback when Supabase is unavailable.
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
