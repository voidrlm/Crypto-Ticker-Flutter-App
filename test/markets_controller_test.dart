import 'package:crypto_ticker_app/services/coin_api.dart';
import 'package:crypto_ticker_app/state/markets_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  MarketsController make(List<Object> responses) =>
      MarketsController(FakeRepository(responses), autoRefreshInterval: null);

  test('loads coins and computes summary stats', () async {
    final c = make([sampleCoins]);
    await c.refresh();
    expect(c.hasData, isTrue);
    expect(c.error, isNull);
    expect(c.lastUpdated, isNotNull);
    expect(c.gainers, 2);
    expect(c.losers, 1);
    expect(c.totalMarketCap, 1.2e12 + 3.8e11 + 1.7e10);
  });

  test('defaults to market cap descending', () async {
    final c = make([sampleCoins]);
    await c.refresh();
    expect(c.visibleCoins.map((e) => e.symbol), ['BTC', 'ETH', 'DOGE']);
  });

  test('sorting by change and toggling direction', () async {
    final c = make([sampleCoins]);
    await c.refresh();
    c.sortBy(SortField.change);
    expect(c.visibleCoins.map((e) => e.symbol), ['DOGE', 'BTC', 'ETH']);
    c.sortBy(SortField.change);
    expect(c.visibleCoins.map((e) => e.symbol), ['ETH', 'BTC', 'DOGE']);
  });

  test('sorting by name defaults to A-Z', () async {
    final c = make([sampleCoins]);
    await c.refresh();
    c.sortBy(SortField.name);
    expect(c.visibleCoins.map((e) => e.symbol), ['BTC', 'DOGE', 'ETH']);
  });

  test('search matches name or symbol, case-insensitively', () async {
    final c = make([sampleCoins]);
    await c.refresh();
    c.setQuery('eth');
    expect(c.visibleCoins.single.symbol, 'ETH');
    c.setQuery('Doge');
    expect(c.visibleCoins.single.symbol, 'DOGE');
    c.setQuery('zzz');
    expect(c.visibleCoins, isEmpty);
  });

  test('keeps existing data when a refresh fails', () async {
    final c = make([sampleCoins, const CoinApiException('offline')]);
    await c.refresh();
    await c.refresh();
    expect(c.error, 'offline');
    expect(c.allCoins, hasLength(3));
  });
}
