import 'package:crypto_ticker_app/models/coin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses a CoinGecko market entry', () {
    final coin = Coin.fromJson({
      'id': 'bitcoin',
      'symbol': 'btc',
      'name': 'Bitcoin',
      'image': 'https://example.com/btc.png',
      'current_price': 64000,
      'market_cap': 1260000000000,
      'market_cap_rank': 1,
      'total_volume': 25000000000.5,
      'high_24h': 65000,
      'low_24h': 63000,
      'price_change_24h': -500.25,
      'price_change_percentage_24h': -0.77,
      'circulating_supply': 19700000,
      'ath': 73000,
      'sparkline_in_7d': {
        'price': [60000, 61000.5, 64000],
      },
    });

    expect(coin.symbol, 'BTC');
    expect(coin.currentPrice, 64000.0);
    expect(coin.marketCapRank, 1);
    expect(coin.priceChangePercentage24h, -0.77);
    expect(coin.isUp, isFalse);
    expect(coin.sparkline7d, [60000.0, 61000.5, 64000.0]);
  });

  test('tolerates missing and null fields', () {
    final coin = Coin.fromJson({
      'id': 'x',
      'symbol': 'x',
      'name': 'X',
      'current_price': null,
      'market_cap': null,
      'sparkline_in_7d': null,
    });
    expect(coin.currentPrice, 0);
    expect(coin.marketCap, isNull);
    expect(coin.sparkline7d, isEmpty);
    expect(coin.image, '');
  });
}
