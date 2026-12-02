import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/coin_api.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(CryptoTickerApp(repository: CoinGeckoApi()));
}

class CryptoTickerApp extends StatelessWidget {
  const CryptoTickerApp({
    super.key,
    required this.repository,
    this.autoRefresh = const Duration(seconds: 60),
  });

  final CoinRepository repository;
  final Duration? autoRefresh;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crypto Ticker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeScreen(repository: repository, autoRefresh: autoRefresh),
    );
  }
}
