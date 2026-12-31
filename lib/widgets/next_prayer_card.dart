import 'package:flutter/material.dart';

import '../models/prayer.dart';
import '../utils/format.dart';

// The big card with the countdown to the next bang.
class NextPrayerCard extends StatelessWidget {
  final Prayer next;
  final Duration left;
  final String hijriDate;

  const NextPrayerCard({
    super.key,
    required this.next,
    required this.left,
    required this.hijriDate,
  });

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFF2CF7E);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF0B3D3A), Color(0xFF14705C)],
        ),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          children: [
            Text(kurdishDigits(hijriDate)),
            const SizedBox(height: 20),
            const Text('بانگی داهاتوو', style: TextStyle(color: gold)),
            Text(
              '${next.name}  ${formatTime(next.time)}',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            FittedBox(
              child: Text(
                formatCountdown(left),
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 52,
                  color: gold,
                  fontWeight: FontWeight.w300,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
