import 'package:flutter/material.dart';

import '../models/prayer.dart';
import '../utils/format.dart';

class PrayerTile extends StatelessWidget {
  final Prayer prayer;
  final bool isNext;
  final bool isDone;
  final VoidCallback? onToggle;

  const PrayerTile({
    super.key,
    required this.prayer,
    required this.isNext,
    required this.isDone,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final weight = isNext ? FontWeight.bold : FontWeight.normal;
    return Card(
      elevation: 0,
      color: isNext ? scheme.primaryContainer : scheme.surfaceContainerLow,
      child: ListTile(
        onTap: onToggle,
        leading: Icon(
          isDone ? Icons.check_circle : Icons.circle_outlined,
          color: onToggle == null ? scheme.outlineVariant : scheme.primary,
        ),
        title: Text(prayer.name, style: TextStyle(fontWeight: weight)),
        trailing: Text(
          formatTime(prayer.time),
          style: TextStyle(fontSize: 18, fontWeight: weight),
        ),
      ),
    );
  }
}
