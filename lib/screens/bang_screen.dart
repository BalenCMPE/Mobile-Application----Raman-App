import 'package:flutter/material.dart';

import '../models/zhikr.dart';
import '../utils/format.dart';
import '../widgets/zhikr_text.dart';

// The words of the bang, and the dua after it.
class BangScreen extends StatelessWidget {
  const BangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final line in bangWords)
          ListTile(
            title: ZhikrText(line.text),
            subtitle: line.fajrOnly
                ? const Text('تەنها بۆ بانگی بەیانی')
                : null,
            trailing: CircleAvatar(
              backgroundColor: scheme.primaryContainer,
              child: Text(kurdishDigits('${line.repeat}×')),
            ),
          ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('دوای بانگ', style: TextStyle(color: scheme.primary)),
                const SizedBox(height: 8),
                const ZhikrText(duaAfterBang, align: TextAlign.center),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
