import 'package:flutter/material.dart';

import '../models/zhikr_categories.dart';
import '../utils/format.dart';
import 'category_screen.dart';
import 'tasbihat_screen.dart';

// The free tasbih on top, and the categories of zhikrs under it.
class ZhikrScreen extends StatelessWidget {
  const ZhikrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: zhikrCategories.length,
            itemBuilder: (context, index) {
              final category = zhikrCategories[index];
              return Card(
                elevation: 0,
                color: scheme.surfaceContainerLow,
                child: ListTile(
                  leading: Icon(category.icon, color: scheme.primary),
                  title: Text(category.title),
                  trailing: Text(
                    kurdishDigits(category.zhikrs.length),
                    style: TextStyle(fontSize: 18, color: scheme.primary),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => CategoryScreen(category: category),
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
