import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/coin.dart';
import '../services/coin_api.dart';

enum SortField { marketCap, price, change, name }

/// Holds the market list, loading/error state, search and sorting.
class MarketsController extends ChangeNotifier {
  MarketsController(
    this._repository, {
    this.autoRefreshInterval = const Duration(seconds: 60),
  });

  final CoinRepository _repository;
  final Duration? autoRefreshInterval;
  Timer? _timer;

  List<Coin> _coins = const [];
  bool _loading = false;
  String? _error;
  DateTime? _lastUpdated;
  String _query = '';
  SortField _sortField = SortField.marketCap;
  bool _ascending = false;

  List<Coin> get allCoins => _coins;
  bool get isLoading => _loading;
  String? get error => _error;
  DateTime? get lastUpdated => _lastUpdated;
  String get query => _query;
  SortField get sortField => _sortField;
  bool get ascending => _ascending;
  bool get hasData => _coins.isNotEmpty;

  /// The coins after applying the current search and sort.
  List<Coin> get visibleCoins {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? List<Coin>.of(_coins)
        : _coins
            .where((c) =>
                c.name.toLowerCase().contains(q) ||
                c.symbol.toLowerCase().contains(q))
            .toList();

    int compare(Coin a, Coin b) {
      switch (_sortField) {
        case SortField.marketCap:
          return (a.marketCap ?? 0).compareTo(b.marketCap ?? 0);
        case SortField.price:
          return a.currentPrice.compareTo(b.currentPrice);
        case SortField.change:
          return (a.priceChangePercentage24h ?? 0)
              .compareTo(b.priceChangePercentage24h ?? 0);
        case SortField.name:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
    }

    filtered.sort((a, b) => _ascending ? compare(a, b) : compare(b, a));
    return filtered;
  }

  /// Aggregate market cap of the loaded coins.
  double get totalMarketCap =>
      _coins.fold(0, (sum, c) => sum + (c.marketCap ?? 0));

  /// Market-cap weighted average 24h change of the loaded coins.
  double get weightedChange {
    final total = totalMarketCap;
    if (total == 0) return 0;
    return _coins.fold<double>(
          0,
          (sum, c) =>
              sum + (c.marketCap ?? 0) * (c.priceChangePercentage24h ?? 0),
        ) /
        total;
  }

  int get gainers =>
      _coins.where((c) => (c.priceChangePercentage24h ?? 0) > 0).length;
  int get losers =>
      _coins.where((c) => (c.priceChangePercentage24h ?? 0) < 0).length;

  void start() {
    refresh();
    if (autoRefreshInterval != null) {
      _timer?.cancel();
      _timer = Timer.periodic(autoRefreshInterval!, (_) => refresh());
    }
  }

  Future<void> refresh() async {
    if (_loading) return;
    _loading = true;
    notifyListeners();
    try {
      _coins = await _repository.fetchMarkets();
      _error = null;
      _lastUpdated = DateTime.now();
    } on CoinApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Something went wrong.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  /// Selects a sort field; selecting the active field flips the direction.
  void sortBy(SortField field) {
    if (field == _sortField) {
      _ascending = !_ascending;
    } else {
      _sortField = field;
      _ascending = field == SortField.name;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
