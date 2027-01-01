import 'package:flutter/material.dart';

import '../models/zhikr_categories.dart';
import '../services/app_storage.dart';
import '../utils/format.dart';
import '../widgets/zhikr_text.dart';
import 'counter_screen.dart';

// The zhikrs of one category. Tapping one opens its counter.
class CategoryScreen extends StatelessWidget {
  final ZhikrCategory category;

  const CategoryScreen({super.key, required this.category});

  // Puts every counter of this category back to zero, ready for a new day.
  Future<void> _resetAll(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    for (var i = 0; i < category.zhikrs.length; i++) {
      await AppStorage().saveCount(category.firstKey + i, 0);
    }
    messenger.showSnackBar(
      const SnackBar(content: Text('هەموو ژمارەکان سفر کرانەوە')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(category.title),
        actions: [
          IconButton(
            tooltip: 'سفرکردنەوەی هەمووی',
            onPressed: () => _resetAll(context),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: category.zhikrs.length,
        itemBuilder: (context, index) {
          final zhikr = category.zhikrs[index];
          final note = zhikr.note;
          return Card(
            elevation: 0,
            color: scheme.surfaceContainerLow,
            child: ListTile(
              title: ZhikrText(zhikr.text),
              subtitle: note == null ? null : Text(note),
              trailing: Text(
                kurdishDigits('${zhikr.repeat}×'),
                style: TextStyle(fontSize: 18, color: scheme.primary),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => CounterScreen(
                    storageKey: category.firstKey + index,
                    zhikr: zhikr,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
