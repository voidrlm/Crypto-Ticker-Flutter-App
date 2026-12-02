# Crypto Ticker

A clean, fast Flutter app for tracking the top 100 cryptocurrencies by market cap, powered by the free [CoinGecko API](https://www.coingecko.com/en/api).

<p>
  <img src="docs/screenshots/home-dark.png" width="260" alt="Market list (dark)">
  <img src="docs/screenshots/detail-dark.png" width="260" alt="Coin details (dark)">
  <img src="docs/screenshots/home-light.png" width="260" alt="Market list (light)">
</p>

## Features

- **Market overview**: total top-100 market cap, a cap-weighted 24h change, and how many coins are up or down
- **Live list** with rank, logo, 7-day sparkline, price and 24h change
- **Search** by name or symbol, and **sort** by market cap, 24h change, price or name
- **Coin details**: 7-day chart, 24h range, market cap, volume, supply and all-time high
- **Auto-refresh** every 60 seconds and when the app returns to the foreground, plus pull-to-refresh
- **Light and dark themes** that follow the system setting
- Graceful **error handling**: retry screen on first failure; if a later refresh fails, the existing data stays on screen and a snackbar shows the error
- Responsive layout that stays readable on tablets, desktop and the web

## Getting started

Requires Flutter (stable channel) with Dart 3.5 or newer.

```bash
flutter pub get
flutter run
```

## Project structure

```
lib/
  main.dart                  App entry point and MaterialApp
  models/coin.dart           Coin model + JSON parsing
  services/coin_api.dart     CoinGecko client (Dio) and repository interface
  state/markets_controller.dart  Loading, refresh, search and sort state
  screens/                   Home screen and coin detail sheet
  widgets/                   Sparkline, change badge, coin tile, avatar
  theme/app_theme.dart       Light/dark themes and market up/down colors
  utils/formatters.dart      Price, percent and compact number formatting
test/                        Unit and widget tests (no network needed)
```

## Testing

```bash
flutter analyze
flutter test
```

CI (`.github/workflows/ci.yml`) checks formatting, runs the analyzer and the tests, then builds a release APK on every push and pull request.

## Releasing

Bump `version:` in `pubspec.yaml` (`<semver>+<build number>`). The build number must increase for every store upload.

### Android

1. Create an upload keystore (once):
   ```bash
   keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA \
     -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties`. It is git-ignored, so never commit it:
   ```properties
   storePassword=<password>
   keyPassword=<password>
   keyAlias=upload
   storeFile=/absolute/path/to/upload-keystore.jks
   ```
3. Build the Play Store bundle:
   ```bash
   flutter build appbundle --release
   ```

Without `key.properties`, release builds fall back to the debug key. That is fine for local testing, but the Play Store won't accept it.

Application ID: `com.voidrlm.crypto_ticker_app`

### iOS

Open `ios/Runner.xcworkspace` in Xcode, set your signing team, then:

```bash
flutter build ipa --release
```

Bundle ID: `com.voidrlm.cryptoTickerApp`

### Web

```bash
flutter build web --release
```

## Attribution

Market data is provided by [CoinGecko](https://www.coingecko.com). The free API is rate-limited, so very frequent refreshes may briefly return "Too many requests".

## License

See [LICENSE](LICENSE).
