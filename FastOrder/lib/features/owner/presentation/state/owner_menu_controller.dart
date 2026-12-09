import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../menu/domain/entities/food_category.dart';
import '../../../menu/domain/entities/food_item.dart';
import '../../../menu/domain/entities/price_option.dart';
import '../../../menu/domain/repositories/menu_repository.dart';
import '../../domain/entities/owner_menu_line.dart';

class OwnerMenuController extends ChangeNotifier {
  OwnerMenuController(
    this._menuRepository, {
    List<FoodItem>? initialCatalog,
  }) {
    if (initialCatalog != null && initialCatalog.isNotEmpty) {
      _catalog = List<FoodItem>.from(initialCatalog);
      _rebuildLines();
      _isLoading = false;
      _hydrated = true;
    }
    _init();
  }

  final MenuRepository _menuRepository;
  StreamSubscription<List<FoodItem>>? _subscription;

  List<FoodItem> _catalog = [];
  late List<OwnerMenuLine> _lines = [];
  String _searchQuery = '';
  bool _isLoading = true;
  bool _hydrated = false;
  Timer? _hydrationTimeout;
  Timer? _scheduleRefreshTimer;
  String? _error;

  /// True until the first menu stream event (or hydration timeout).
  bool get isHydrated => _hydrated;

  bool get isLoading => _isLoading && _catalog.isEmpty;
  String? get error => _error;

  List<OwnerMenuLine> get lines => _lines;

  String get searchQuery => _searchQuery;

  int get totalItems => _lines.length;

  int get availableCount => _lines.where((e) => e.isOrderableNow).length;

  /// All menu items for customer browsing (includes unavailable & scheduled).
  List<FoodItem> get displayItems => List<FoodItem>.unmodifiable(_catalog);

  List<FoodItem> get customerItems {
    return [
      for (final item in _catalog)
        if (item.isOrderableNow) item,
    ];
  }

  int get averagePrice {
    if (_lines.isEmpty) return 0;
    final sum = _lines.fold<int>(0, (acc, e) => acc + e.price);
    return (sum / _lines.length).round();
  }

  List<OwnerMenuLine> get filteredLines {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _lines;
    return _lines.where((line) {
      return line.name.toLowerCase().contains(q) ||
          line.vendor.toLowerCase().contains(q) ||
          line.description.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  OwnerMenuLine lineById(String id) => _lines.firstWhere((e) => e.id == id);

  FoodItem? itemById(String id) {
    for (final item in _catalog) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> _init() async {
    _hydrationTimeout = Timer(const Duration(seconds: 4), _markHydrated);
    try {
      _subscription = _menuRepository
          .watchMenu(includeUnavailable: true)
          .listen(
        (items) {
          _catalog = items;
          _rebuildLines();
          _error = null;
          _isLoading = false;
          _markHydrated();
          notifyListeners();
        },
        onError: (Object error) {
          _error = error.toString();
          _isLoading = false;
          _markHydrated();
          notifyListeners();
        },
      );
    } catch (error) {
      _error = error.toString();
      _isLoading = false;
      _markHydrated();
      notifyListeners();
    }
  }

  void _markHydrated() {
    if (_hydrated) return;
    _hydrated = true;
    _hydrationTimeout?.cancel();
    _hydrationTimeout = null;
  }

  void _rebuildLines() {
    _lines = [
      for (final item in _catalog)
        OwnerMenuLine(
          id: item.id,
          name: item.name,
          kannadaName: item.kannadaName,
          vendor: item.menuSection,
          assetImage: item.assetImage,
          description: item.description,
          category: item.category,
          price: item.price,
          isAvailable: item.isAvailable,
          stockRemaining: item.stockRemaining,
          availableAt: item.availableAt,
        ),
    ];
    _scheduleNextRefresh();
  }

  void _scheduleNextRefresh() {
    _scheduleRefreshTimer?.cancel();
    DateTime? next;
    for (final line in _lines) {
      final at = line.availableAt;
      if (at != null && at.isAfter(DateTime.now())) {
        if (next == null || at.isBefore(next)) next = at;
      }
    }
    if (next == null) return;
    final delay = next.difference(DateTime.now());
    _scheduleRefreshTimer = Timer(
      delay + const Duration(seconds: 1),
      () {
        notifyListeners();
        _scheduleNextRefresh();
      },
    );
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  Future<void> setPrice(String id, int price) async {
    await _persistItem(
      id,
      (item) => item.copyWith(
        priceOptions: _replacePrimaryPrice(item.priceOptions, price),
      ),
    );
  }

  Future<void> setAvailable(String id, bool value) async {
    await _persistItem(id, (item) => item.copyWith(isAvailable: value));
  }

  Future<void> setStock(String id, int stock) async {
    await _persistItem(
      id,
      (item) => item.copyWith(stockRemaining: stock.clamp(0, 99999)),
    );
  }

  Future<void> addStock(String id, int delta) async {
    final item = itemById(id);
    if (item == null) return;
    await setStock(id, item.stockRemaining + delta);
  }

  Future<void> updateLine({
    required String id,
    required String name,
    required String vendor,
    required String description,
    required FoodCategory category,
    required int price,
    required bool isAvailable,
    required int stockRemaining,
    DateTime? availableAt,
    bool clearAvailableAt = false,
  }) async {
    await _persistItem(
      id,
      (item) => item.copyWith(
        name: name.trim().isEmpty ? item.name : name.trim(),
        menuSection: vendor.trim().isEmpty ? item.menuSection : vendor.trim(),
        description: description.trim(),
        category: category,
        isAvailable: isAvailable,
        stockRemaining: stockRemaining.clamp(0, 99999),
        availableAt: availableAt,
        clearAvailableAt: clearAvailableAt,
        priceOptions: _replacePrimaryPrice(item.priceOptions, price),
      ),
    );
  }

  Future<void> _persistItem(
    String id,
    FoodItem Function(FoodItem item) transform,
  ) async {
    final item = itemById(id);
    if (item == null) return;
    final updated = transform(item);
    final index = _catalog.indexWhere((e) => e.id == id);
    if (index >= 0) {
      _catalog[index] = updated;
      _rebuildLines();
      notifyListeners();
    }
    await _menuRepository.upsertMenuItem(updated);
  }

  List<PriceOption> _replacePrimaryPrice(List<PriceOption> options, int price) {
    if (options.isEmpty) {
      return [PriceOption(label: '', amount: price.clamp(0, 999999))];
    }
    final result = <PriceOption>[];
    var replaced = false;
    for (final option in options) {
      if (!replaced && option.isOrderable) {
        replaced = true;
        result.add(
          PriceOption(
            label: option.label,
            amount: price.clamp(0, 999999),
            displayText: option.displayText,
          ),
        );
      } else {
        result.add(option);
      }
    }
    return result;
  }

  @override
  void dispose() {
    _hydrationTimeout?.cancel();
    _scheduleRefreshTimer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}
