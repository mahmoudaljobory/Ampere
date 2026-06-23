import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Key-value row used across result cards (ampere, solar, bill, scanner).
class InfoRow extends StatelessWidget {
  const InfoRow(
    this.label,
    this.value, {
    super.key,
    this.color,
    this.flexibleValue = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool flexibleValue;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(label)),
          flexibleValue
              ? Flexible(
                  child: Text(value,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: color ?? AmpereColors.charge)))
              : Text(value,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: color ?? AmpereColors.charge)),
        ]),
      );
}
