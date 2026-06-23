import 'package:flutter/material.dart';

/// Colored alert container with icon, used for warnings/errors across screens.
class AlertBox extends StatelessWidget {
  const AlertBox({
    super.key,
    required this.color,
    required this.icon,
    required this.text,
  });

  final Color color;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(.5)),
        ),
        child: Row(children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
              child:
                  Text(text, style: Theme.of(context).textTheme.bodySmall)),
        ]),
      );
}
