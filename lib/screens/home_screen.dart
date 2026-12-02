import 'package:flutter/material.dart';

import '../models/coin.dart';
import '../services/coin_api.dart';
import '../state/markets_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/change_badge.dart';
import '../widgets/coin_tile.dart';
import 'coin_detail_sheet.dart';

const _maxContentWidth = 720.0;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository, this.autoRefresh});

  final CoinRepository repository;

  /// Interval for automatic refreshes; `null` disables them.
  final Duration? autoRefresh;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late final MarketsController _controller;
  final _searchController = TextEditingController();
  String? _shownError;

  @override
  void initState() {
    super.initState();
    _controller = MarketsController(
      widget.repository,
      autoRefreshInterval: widget.autoRefresh,
    );
    _controller
      ..addListener(_onControllerChanged)
      ..start();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Catch up immediately when the user comes back to the app.
    if (state == AppLifecycleState.resumed) _controller.refresh();
  }

  void _onControllerChanged() {
    final error = _controller.error;
    // When we already have data, surface refresh failures as a snackbar
    // instead of replacing the list with an error screen.
    if (error != null &&
        error != _shownError &&
        _controller.hasData &&
        !_controller.isLoading) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
    _shownError = error;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final width = MediaQuery.sizeOf(context).width;
          final hPad = width > _maxContentWidth + 32
              ? (width - _maxContentWidth) / 2
              : 16.0;

          return RefreshIndicator(
            onRefresh: _controller.refresh,
            edgeOffset: MediaQuery.paddingOf(context).top + kToolbarHeight,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                _buildAppBar(context),
                ..._buildBody(context, hPad),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);
    final updated = _controller.lastUpdated;
    return SliverAppBar(
      pinned: true,
      titleSpacing: 20,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Markets',
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
          ),
          if (updated != null)
            Text(
              'Updated ${Fmt.time(updated)}',
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: _controller.isLoading
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: _controller.refresh,
                ),
        ),
      ],
    );
  }

  List<Widget> _buildBody(BuildContext context, double hPad) {
    // First load: skeleton rows.
    if (!_controller.hasData && _controller.isLoading) {
      return [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(hPad - 4, 8, hPad - 4, 0),
          sliver: SliverList.builder(
            itemCount: 12,
            itemBuilder: (_, __) => const CoinTileSkeleton(),
          ),
        ),
      ];
    }

    // Nothing loaded and the request failed.
    if (!_controller.hasData) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _MessageView(
            icon: Icons.cloud_off_rounded,
            title: "Couldn't load prices",
            message: _controller.error ?? 'Something went wrong.',
            action: FilledButton.icon(
              onPressed: _controller.refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ),
        ),
      ];
    }

    final coins = _controller.visibleCoins;
    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 0),
        sliver: SliverToBoxAdapter(child: _MarketOverview(_controller)),
      ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 8),
        sliver: SliverToBoxAdapter(child: _buildSearchAndSort(context)),
      ),
      if (coins.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: _MessageView(
            icon: Icons.search_off_rounded,
            title: 'No matches',
            message: 'No coin matches "${_controller.query.trim()}".',
          ),
        )
      else
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: hPad - 4),
          sliver: SliverList.builder(
            itemCount: coins.length,
            itemBuilder: (context, i) => CoinTile(
              key: ValueKey(coins[i].id),
              coin: coins[i],
              onTap: () => _openDetails(coins[i]),
            ),
          ),
        ),
      SliverSafeArea(
        top: false,
        sliver: SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Text(
              'Market data provided by CoinGecko',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
        ),
      ),
    ];
  }

  Widget _buildSearchAndSort(BuildContext context) {
    const fields = {
      SortField.marketCap: 'Market cap',
      SortField.change: '24h change',
      SortField.price: 'Price',
      SortField.name: 'Name',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          onChanged: _controller.setQuery,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search coins',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _controller.query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _searchController.clear();
                      _controller.setQuery('');
                    },
                  ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (final entry in fields.entries) ...[
                ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(entry.value),
                      if (_controller.sortField == entry.key) ...[
                        const SizedBox(width: 4),
                        Icon(
                          _controller.ascending
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          size: 14,
                        ),
                      ],
                    ],
                  ),
                  selected: _controller.sortField == entry.key,
                  onSelected: (_) => _controller.sortBy(entry.key),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _openDetails(Coin coin) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: _maxContentWidth),
      builder: (_) => CoinDetailSheet(coin: coin),
    );
  }
}

class _MarketOverview extends StatelessWidget {
  const _MarketOverview(this.controller);

  final MarketsController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final market = context.marketColors;
    final gainers = controller.gainers;
    final losers = controller.losers;
    final total = gainers + losers;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top 100 market cap',
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      Fmt.compactUsd(controller.totalMarketCap),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ChangeBadge(change: controller.weightedChange, large: true),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 6,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (gainers > 0)
                      Expanded(
                          flex: gainers, child: ColoredBox(color: market.up)),
                    if (gainers > 0 && losers > 0) const SizedBox(width: 3),
                    if (losers > 0)
                      Expanded(
                          flex: losers, child: ColoredBox(color: market.down)),
                    if (total == 0)
                      Expanded(
                        child: ColoredBox(color: scheme.surfaceContainerHigh),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '$gainers gaining',
                  style:
                      theme.textTheme.labelMedium?.copyWith(color: market.up),
                ),
                const Spacer(),
                Text(
                  '$losers falling',
                  style:
                      theme.textTheme.labelMedium?.copyWith(color: market.down),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}
