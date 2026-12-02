import 'package:dio/dio.dart';

import '../models/coin.dart';

/// Thrown when market data could not be loaded.
class CoinApiException implements Exception {
  const CoinApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Abstraction over the market data source so it can be faked in tests.
abstract class CoinRepository {
  Future<List<Coin>> fetchMarkets();
}

/// Fetches market data from the public CoinGecko API.
class CoinGeckoApi implements CoinRepository {
  CoinGeckoApi({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://api.coingecko.com/api/v3',
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
                headers: {'Accept': 'application/json'},
              ),
            );

  final Dio _dio;

  @override
  Future<List<Coin>> fetchMarkets() async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/coins/markets',
        queryParameters: const {
          'vs_currency': 'usd',
          'order': 'market_cap_desc',
          'per_page': 100,
          'page': 1,
          'sparkline': true,
          'price_change_percentage': '24h',
        },
      );
      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(Coin.fromJson)
          .toList(growable: false);
    } on DioException catch (e) {
      throw CoinApiException(_describe(e));
    } catch (_) {
      throw const CoinApiException('Received an unexpected response.');
    }
  }

  static String _describe(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'The request timed out. Check your connection and try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      case DioExceptionType.badResponse:
        if (e.response?.statusCode == 429) {
          return 'Too many requests. Please wait a minute and try again.';
        }
        return 'The server returned an error (${e.response?.statusCode}).';
      default:
        return 'Could not load market data.';
    }
  }
}
