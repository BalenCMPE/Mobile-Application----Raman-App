import 'package:flutter/material.dart';

import '../models/city.dart';

// A grid of cities. Tapping one sends its number back.
class CitiesScreen extends StatelessWidget {
  final int selected;

  const CitiesScreen({super.key, required this.selected});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('شارەکەت هەڵبژێرە')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisExtent: 110,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: cities.length,
        itemBuilder: (context, index) {
          final isSelected = index == selected;
          return Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            color: isSelected
                ? scheme.primaryContainer
                : scheme.surfaceContainerLow,
            child: InkWell(
              onTap: () => Navigator.pop(context, index),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isSelected ? Icons.check_circle : Icons.location_city,
                    color: scheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(cities[index].name),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
