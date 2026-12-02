import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// A pill showing a percentage change, colored green or red.
class ChangeBadge extends StatelessWidget {
  const ChangeBadge({super.key, required this.change, this.large = false});

  final double? change;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final color = context.marketColors.forChange(change);
    final up = (change ?? 0) >= 0;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 10 : 8,
        vertical: large ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(large ? 10 : 8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            up ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded,
            size: large ? 22 : 18,
            color: color,
          ),
          Text(
            Fmt.percent(change).replaceFirst(RegExp(r'^[+-]'), ''),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: large ? 15 : 13,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
