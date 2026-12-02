import 'package:flutter/material.dart';

import '../models/coin.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'change_badge.dart';
import 'coin_avatar.dart';
import 'sparkline.dart';

/// One row in the market list.
class CoinTile extends StatelessWidget {
  const CoinTile({super.key, required this.coin, required this.onTap});

  final Coin coin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final showSpark =
        MediaQuery.sizeOf(context).width >= 360 && coin.sparkline7d.length > 1;
    const tabular = [FontFeature.tabularFigures()];

    return Semantics(
      button: true,
      label: '${coin.name}, ${Fmt.price(coin.currentPrice)}, '
          '${Fmt.percent(coin.priceChangePercentage24h)} in 24 hours',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 26,
                child: Text(
                  '${coin.marketCapRank ?? '–'}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: muted,
                    fontFeatures: tabular,
                  ),
                ),
              ),
              CoinAvatar(coin: coin),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coin.symbol,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      coin.name,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (showSpark) ...[
                SizedBox(
                  width: 64,
                  height: 30,
                  child: Sparkline(
                    data: coin.sparkline7d,
                    color: context.marketColors.forChange(
                      coin.sparkline7d.last - coin.sparkline7d.first,
                    ),
                    strokeWidth: 1.4,
                    fill: false,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 92),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Fmt.price(coin.currentPrice),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: tabular,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ChangeBadge(change: coin.priceChangePercentage24h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Placeholder row shown while the first load is in progress.
class CoinTileSkeleton extends StatelessWidget {
  const CoinTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme.surfaceContainerHigh;
    Widget bar(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(6),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        children: [
          const SizedBox(width: 26),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [bar(48, 14), const SizedBox(height: 6), bar(90, 10)],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [bar(72, 14), const SizedBox(height: 6), bar(52, 18)],
          ),
        ],
      ),
    );
  }
}
