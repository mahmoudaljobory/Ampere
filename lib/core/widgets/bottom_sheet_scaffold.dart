import 'package:flutter/material.dart';

/// Opens a keyboard-aware modal bottom sheet with consistent padding.
///
/// [builder] receives a `setState`-like callback when [stateful] is true,
/// enabling local state management inside the sheet.
Future<T?> showAmpereBottomSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext ctx, StateSetter setSheet) builder,
  bool stateful = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
      child: stateful
          ? StatefulBuilder(
              builder: (ctx2, setSheet) => builder(ctx2, setSheet))
          : builder(ctx, (_) {}),
    ),
  );
}
