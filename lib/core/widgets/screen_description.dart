import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Muted description text shown at the top of calculator/tool screens.
class ScreenDescription extends StatelessWidget {
  const ScreenDescription(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: AmpereColors.darkMuted),
      );
}
