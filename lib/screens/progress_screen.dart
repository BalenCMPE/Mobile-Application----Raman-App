import 'package:flutter/material.dart';

import '../models/prayer.dart';
import '../services/app_storage.dart';
import '../utils/format.dart';

const List<String> _weekDays = [
  'دووشەممە',
  'سێشەممە',
  'چوارشەممە',
  'پێنجشەممە',
  'هەینی',
  'شەممە',
  'یەکشەممە',
];

// How many prayers were ticked on each of the last seven days.
class ProgressScreen extends StatefulWidget {
  final DateTime today;

  const ProgressScreen({super.key, required this.today});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late final Future<List<int>> _counts = _load();

  DateTime _day(int daysAgo) => DateTime(
    widget.today.year,
    widget.today.month,
    widget.today.day - daysAgo,
  );

  Future<List<int>> _load() async {
    final counts = <int>[];
    for (var i = 0; i < 7; i++) {
      counts.add((await AppStorage().loadDone(_day(i))).length);
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<int>>(
      future: _counts,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final counts = snapshot.data!;
        final total = counts.fold(0, (sum, count) => sum + count);
        final perDay = prayerNames.length;
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              '٧ ڕۆژی ڕابردوو',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              kurdishDigits('$total / ${perDay * 7}'),
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            for (var i = 0; i < 7; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 90,
                      child: Text(
                        i == 0 ? 'ئەمڕۆ' : _weekDays[_day(i).weekday - 1],
                      ),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: counts[i] / perDay,
                        minHeight: 12,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(kurdishDigits(counts[i])),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
