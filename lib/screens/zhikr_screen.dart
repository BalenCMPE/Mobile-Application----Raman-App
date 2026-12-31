import 'package:flutter/material.dart';

import '../models/zhikr.dart';
import '../utils/format.dart';
import '../widgets/zhikr_text.dart';
import 'counter_screen.dart';
import 'tasbihat_screen.dart';

class ZhikrScreen extends StatelessWidget {
  const ZhikrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          elevation: 0,
          color: scheme.primaryContainer,
          child: ListTile(
            leading: Icon(Icons.touch_app, color: scheme.primary),
            title: const Text('تەزبیحات'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => const TasbihatScreen(),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            'دوای نوێژ',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: afterPrayerZhikrs.length,
            itemBuilder: (context, index) {
              final zhikr = afterPrayerZhikrs[index];
              return Card(
                elevation: 0,
                color: scheme.surfaceContainerLow,
                child: ListTile(
                  title: ZhikrText(zhikr.text),
                  trailing: Text(
                    kurdishDigits('${zhikr.repeat}×'),
                    style: TextStyle(fontSize: 18, color: scheme.primary),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) =>
                          CounterScreen(index: index, zhikr: zhikr),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
