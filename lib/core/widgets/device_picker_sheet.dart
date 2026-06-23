import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../../features/ampere/data/device_catalog.dart';
import '../../features/ampere/domain/device.dart';

/// Reusable bottom sheet showing the device catalog grouped by category.
///
/// [onPick] is called with the selected [Device].
void showDevicePickerSheet(
  BuildContext context, {
  required void Function(Device device) onPick,
}) {
  final byCategory = <String, List<Device>>{};
  for (final d in deviceCatalog) {
    byCategory.putIfAbsent(d.category, () => []).add(d);
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .75,
      builder: (ctx, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.all(16),
        children: [
          for (final entry in byCategory.entries) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(entry.key,
                  style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                      color: AmpereColors.volt, fontWeight: FontWeight.w700)),
            ),
            ...entry.value.map((d) => ListTile(
                  title: Text(d.name),
                  trailing: Text('${d.watts.round()} واط',
                      style: Theme.of(ctx)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AmpereColors.darkMuted)),
                  onTap: () {
                    onPick(d);
                    Navigator.pop(ctx);
                  },
                )),
          ],
        ],
      ),
    ),
  );
}
