import 'package:flutter/material.dart';

import '../models/city.dart';
import '../services/app_storage.dart';
import '../services/times_service.dart';
import 'bang_screen.dart';
import 'cities_screen.dart';
import 'home_screen.dart';
import 'progress_screen.dart';
import 'qibla_screen.dart';
import 'zhikr_screen.dart';

// The frame around the five tabs.
class MainScreen extends StatefulWidget {
  final int startCity;
  final TimesService service;
  final DateTime Function() clock;
  final VoidCallback onToggleDark;

  const MainScreen({
    super.key,
    required this.startCity,
    required this.service,
    required this.clock,
    required this.onToggleDark,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _tab = 0;
  late int _city = widget.startCity < cities.length ? widget.startCity : 0;

  Future<void> _pickCity() async {
    final picked = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (context) => CitiesScreen(selected: _city)),
    );
    if (picked == null || !mounted) return;
    setState(() => _city = picked);
    await AppStorage().saveCity(picked);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ڕامان',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          tooltip: 'دۆخی تاریک',
          onPressed: widget.onToggleDark,
          icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
        ),
        actions: [
          TextButton.icon(
            onPressed: _pickCity,
            icon: const Icon(Icons.location_on),
            label: Text(cities[_city].name),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(
            // A new key per city makes the screen load again.
            key: ValueKey(_city),
            city: cities[_city],
            service: widget.service,
            clock: widget.clock,
          ),
          const BangScreen(),
          const ZhikrScreen(),
          // Built only when open, so it always reads the newest ticks.
          if (_tab == 3)
            ProgressScreen(today: widget.clock())
          else
            const SizedBox(),
          // Built only when open, so the compass sensor can rest.
          if (_tab == 4) QiblaScreen(city: cities[_city]) else const SizedBox(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'سەرەکی'),
          NavigationDestination(icon: Icon(Icons.mosque), label: 'بانگ'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'زیکرەکان'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'پێشکەوتن'),
          NavigationDestination(icon: Icon(Icons.explore), label: 'قیبلە'),
        ],
      ),
    );
  }
}
