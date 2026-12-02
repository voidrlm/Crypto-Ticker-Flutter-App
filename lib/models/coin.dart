/// A single cryptocurrency as returned by the CoinGecko `/coins/markets`
/// endpoint.
class Coin {
  const Coin({
    required this.id,
    required this.symbol,
    required this.name,
    required this.image,
    required this.currentPrice,
    this.marketCapRank,
    this.marketCap,
    this.totalVolume,
    this.high24h,
    this.low24h,
    this.priceChange24h,
    this.priceChangePercentage24h,
    this.circulatingSupply,
    this.allTimeHigh,
    this.sparkline7d = const [],
  });

  final String id;
  final String symbol;
  final String name;
  final String image;
  final double currentPrice;
  final int? marketCapRank;
  final double? marketCap;
  final double? totalVolume;
  final double? high24h;
  final double? low24h;
  final double? priceChange24h;
  final double? priceChangePercentage24h;
  final double? circulatingSupply;
  final double? allTimeHigh;

  /// Hourly prices for the last 7 days (oldest first). May be empty.
  final List<double> sparkline7d;

  bool get isUp => (priceChangePercentage24h ?? 0) >= 0;

  factory Coin.fromJson(Map<String, dynamic> json) {
    final sparkline = json['sparkline_in_7d'];
    final prices = sparkline is Map ? sparkline['price'] : null;

    return Coin(
      id: json['id'] as String? ?? '',
      symbol: (json['symbol'] as String? ?? '').toUpperCase(),
      name: json['name'] as String? ?? 'Unknown',
      image: json['image'] as String? ?? '',
      currentPrice: _toDouble(json['current_price']) ?? 0,
      marketCapRank: (json['market_cap_rank'] as num?)?.toInt(),
      marketCap: _toDouble(json['market_cap']),
      totalVolume: _toDouble(json['total_volume']),
      high24h: _toDouble(json['high_24h']),
      low24h: _toDouble(json['low_24h']),
      priceChange24h: _toDouble(json['price_change_24h']),
      priceChangePercentage24h: _toDouble(json['price_change_percentage_24h']),
      circulatingSupply: _toDouble(json['circulating_supply']),
      allTimeHigh: _toDouble(json['ath']),
      sparkline7d: prices is List
          ? prices.whereType<num>().map((e) => e.toDouble()).toList()
          : const [],
    );
  }

  static double? _toDouble(Object? value) =>
      value is num ? value.toDouble() : null;
}
