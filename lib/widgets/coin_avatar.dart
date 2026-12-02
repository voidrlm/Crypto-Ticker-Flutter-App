import 'package:flutter/material.dart';

import '../models/coin.dart';

/// The coin logo, with a lettered fallback while loading or on error.
class CoinAvatar extends StatelessWidget {
  const CoinAvatar({super.key, required this.coin, this.size = 40});

  final Coin coin;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        shape: BoxShape.circle,
      ),
      child: Text(
        coin.symbol.isEmpty ? '?' : coin.symbol.characters.first,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: size * 0.4,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );

    if (coin.image.isEmpty) return fallback;

    return ClipOval(
      child: Image.network(
        coin.image,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
        errorBuilder: (_, __, ___) => fallback,
        frameBuilder: (_, child, frame, wasSync) =>
            wasSync || frame != null ? child : fallback,
      ),
    );
  }
}
