import 'package:crypto_ticker_app/main.dart';
import 'package:crypto_ticker_app/services/coin_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  testWidgets('shows the market list and opens coin details', (tester) async {
    await tester.pumpWidget(
      CryptoTickerApp(
        repository: FakeRepository([sampleCoins]),
        autoRefresh: null,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Markets'), findsOneWidget);
    expect(find.text('BTC'), findsOneWidget);
    expect(find.text(r'$64,000.00'), findsOneWidget);
    expect(find.text('2 gaining'), findsOneWidget);

    await tester.tap(find.text('BTC'));
    await tester.pumpAndSettle();

    expect(find.text('Bitcoin'), findsWidgets);
    expect(find.text('Rank #1'), findsOneWidget);
    expect(find.text('Market cap'), findsWidgets);
  });

  testWidgets('filters with the search field', (tester) async {
    await tester.pumpWidget(
      CryptoTickerApp(
        repository: FakeRepository([sampleCoins]),
        autoRefresh: null,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'doge');
    await tester.pumpAndSettle();
    expect(find.text('DOGE'), findsOneWidget);
    expect(find.text('BTC'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nothing-here');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
  });

  testWidgets('shows an error with retry when the first load fails',
      (tester) async {
    final repo = FakeRepository([
      const CoinApiException('No internet connection.'),
      sampleCoins,
    ]);
    await tester.pumpWidget(
      CryptoTickerApp(repository: repo, autoRefresh: null),
    );
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load prices"), findsOneWidget);
    expect(find.text('No internet connection.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('BTC'), findsOneWidget);
  });
}
