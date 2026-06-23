import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Small labeled metric column used in result cards (cooling, solar, profile).
class StatColumn extends StatelessWidget {
  const StatColumn({
    super.key,
    required this.label,
    required this.value,
    this.color = AmpereColors.volt,
    this.valueStyle,
  });

  final String label;
  final String value;
  final Color color;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AmpereColors.darkMuted)),
          const SizedBox(height: 2),
          Text(value,
              textAlign: TextAlign.center,
              style: valueStyle ??
                  Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700, color: color)),
        ],
      );
}
