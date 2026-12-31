import 'package:flutter/material.dart';

import '../models/tasbih_record.dart';
import '../services/app_storage.dart';
import '../utils/format.dart';
import '../widgets/zhikr_text.dart';

// The saved tasbihs, newest first.
class TasbihatHistoryScreen extends StatefulWidget {
  const TasbihatHistoryScreen({super.key});

  @override
  State<TasbihatHistoryScreen> createState() => _TasbihatHistoryScreenState();
}

class _TasbihatHistoryScreenState extends State<TasbihatHistoryScreen> {
  late final Future<List<TasbihRecord>> _records = AppStorage().loadRecords();

  // 2026-12-31  ٤:٤٢ د.ن
  String _when(DateTime time) {
    final half = time.hour < 12 ? 'پ.ن' : 'د.ن';
    return '${kurdishDigits(dayKey(time))}  ${formatTime(time)} $half';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('پاشەکەوتکراوەکان')),
      body: FutureBuilder<List<TasbihRecord>>(
        future: _records,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox();
          final records = snapshot.data!;
          if (records.isEmpty) {
            return const Center(child: Text('هێشتا هیچ پاشەکەوت نەکراوە.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];
              return Card(
                elevation: 0,
                color: scheme.surfaceContainerLow,
                child: ListTile(
                  title: ZhikrText(record.text),
                  subtitle: Text(_when(record.time)),
                  trailing: Text(
                    kurdishDigits(record.count),
                    style: TextStyle(fontSize: 18, color: scheme.primary),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
