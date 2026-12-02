import 'package:crypto_ticker_app/models/coin.dart';
import 'package:crypto_ticker_app/services/coin_api.dart';

Coin fakeCoin(
  String id,
  String symbol, {
  required int rank,
  required double price,
  required double change,
  double marketCap = 1e9,
}) =>
    Coin(
      id: id,
      symbol: symbol,
      name: id[0].toUpperCase() + id.substring(1),
      image: '',
      currentPrice: price,
      marketCapRank: rank,
      marketCap: marketCap,
      totalVolume: 1e8,
      high24h: price * 1.05,
      low24h: price * 0.95,
      priceChange24h: price * change / 100,
      priceChangePercentage24h: change,
      circulatingSupply: 1e6,
      allTimeHigh: price * 2,
      sparkline7d: [price * 0.9, price * 0.95, price],
    );

final sampleCoins = [
  fakeCoin('bitcoin', 'BTC',
      rank: 1, price: 64000, change: 2.5, marketCap: 1.2e12),
  fakeCoin('ethereum', 'ETH',
      rank: 2, price: 3200, change: -1.2, marketCap: 3.8e11),
  fakeCoin('dogecoin', 'DOGE',
      rank: 3, price: 0.12, change: 8.4, marketCap: 1.7e10),
];

class FakeRepository implements CoinRepository {
  FakeRepository(this.responses);

  /// Each call consumes the next response: a `List<Coin>` or an exception.
  final List<Object> responses;
  int calls = 0;

  @override
  Future<List<Coin>> fetchMarkets() async {
    final r =
        responses[calls < responses.length ? calls : responses.length - 1];
    calls++;
    if (r is Exception) throw r;
    return r as List<Coin>;
  }
}
