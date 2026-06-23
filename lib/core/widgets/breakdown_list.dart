import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Row with a leading icon and text, used for calculation breakdowns.
class BreakdownItem extends StatelessWidget {
  const BreakdownItem(
    this.text, {
    super.key,
    this.icon = Icons.check,
    this.color = AmpereColors.charge,
  });

  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Expanded(
                child:
                    Text(text, style: Theme.of(context).textTheme.bodySmall)),
          ],
        ),
      );
}

/// Builds a list of [BreakdownItem]s from strings (checkmark style).
List<Widget> buildBreakdownList(List<String> items) =>
    items.map((b) => BreakdownItem(b)).toList();

/// Builds a list of [BreakdownItem]s with warning icons.
List<Widget> buildWarningList(List<String> items) => items
    .map((w) => BreakdownItem(w,
        icon: Icons.warning_amber_rounded, color: AmpereColors.warn))
    .toList();
