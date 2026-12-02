import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/coin.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/change_badge.dart';
import '../widgets/coin_avatar.dart';
import '../widgets/sparkline.dart';

/// Bottom sheet with a 7-day chart and key statistics for one coin.
class CoinDetailSheet extends StatelessWidget {
  const CoinDetailSheet({super.key, required this.coin});

  final Coin coin;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          _Header(coin: coin),
          const SizedBox(height: 24),
          _Chart(coin: coin),
          const SizedBox(height: 24),
          if (coin.low24h != null && coin.high24h != null) ...[
            _DayRange(coin: coin),
            const SizedBox(height: 24),
          ],
          _StatsGrid(coin: coin),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.coin});

  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CoinAvatar(coin: coin, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coin.name,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    coin.symbol,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (coin.marketCapRank != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Rank #${coin.marketCapRank}',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            Fmt.price(coin.currentPrice),
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ChangeBadge(change: coin.priceChangePercentage24h, large: true),
            const SizedBox(width: 10),
            Text(
              '${coin.priceChange24h != null && coin.priceChange24h! >= 0 ? '+' : ''}'
              '${Fmt.price(coin.priceChange24h)} today',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: context.marketColors.forChange(coin.priceChange24h),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.coin});

  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = coin.sparkline7d;
    final muted = theme.textTheme.labelSmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    if (data.length < 2) {
      return SizedBox(
        height: 80,
        child: Center(child: Text('No chart data available', style: muted)),
      );
    }

    final weekChange = (data.last - data.first) / data.first * 100;
    final color = context.marketColors.forChange(weekChange);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('Last 7 days',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(
              Fmt.percent(weekChange),
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: Sparkline(data: data, color: color, strokeWidth: 2.2),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text('Low ${Fmt.price(data.reduce(math.min))}', style: muted),
            const Spacer(),
            Text('High ${Fmt.price(data.reduce(math.max))}', style: muted),
          ],
        ),
      ],
    );
  }
}

class _DayRange extends StatelessWidget {
  const _DayRange({required this.coin});

  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final low = coin.low24h!;
    final high = coin.high24h!;
    final t = high > low
        ? ((coin.currentPrice - low) / (high - low)).clamp(0.0, 1.0)
        : 0.5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('24h range',
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            const dot = 12.0;
            return SizedBox(
              height: dot,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: LinearGradient(colors: [
                        context.marketColors.down,
                        context.marketColors.up,
                      ]),
                    ),
                  ),
                  Positioned(
                    left: t * (constraints.maxWidth - dot),
                    child: Container(
                      width: dot,
                      height: dot,
                      decoration: BoxDecoration(
                        color: scheme.onSurface,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: scheme.surfaceContainerLow, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(Fmt.price(low), style: theme.textTheme.labelMedium),
            const Spacer(),
            Text(Fmt.price(high), style: theme.textTheme.labelMedium),
          ],
        ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.coin});

  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final stats = <(String, String)>[
      ('Market cap', Fmt.compactUsd(coin.marketCap)),
      ('Volume (24h)', Fmt.compactUsd(coin.totalVolume)),
      ('24h high', Fmt.price(coin.high24h)),
      ('24h low', Fmt.price(coin.low24h)),
      (
        'Circulating supply',
        coin.circulatingSupply == null
            ? '—'
            : '${Fmt.compact(coin.circulatingSupply)} ${coin.symbol}'
      ),
      ('All-time high', Fmt.price(coin.allTimeHigh)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final itemWidth = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (label, value) in stats)
              SizedBox(
                width: itemWidth,
                child: _StatCard(label: label, value: value),
              ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
