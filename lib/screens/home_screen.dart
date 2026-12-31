import 'dart:async';

import 'package:flutter/material.dart';

import '../models/city.dart';
import '../models/day_times.dart';
import '../models/prayer.dart';
import '../services/app_storage.dart';
import '../services/times_service.dart';
import '../utils/format.dart';
import '../widgets/next_prayer_card.dart';
import '../widgets/prayer_tile.dart';

class HomeScreen extends StatefulWidget {
  final City city;
  final TimesService service;
  final DateTime Function() clock;

  const HomeScreen({
    super.key,
    required this.city,
    required this.service,
    required this.clock,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _now;
  late Future<DayTimes> _times;
  late Timer _timer;
  Set<String> _done = {};

  @override
  void initState() {
    super.initState();
    _now = widget.clock();
    _times = widget.service.fetchTimes(widget.city, _now);
    _loadDone();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  // Runs every second to move the countdown.
  void _tick() {
    final before = _now;
    setState(() => _now = widget.clock());
    if (dayKey(before) != dayKey(_now)) {
      // Midnight passed: a new day needs new times and empty ticks.
      setState(() => _done = {});
      _loadDone();
      _reload();
    }
  }

  void _reload() {
    setState(() {
      _times = widget.service.fetchTimes(widget.city, _now);
    });
  }

  Future<void> _loadDone() async {
    final day = _now;
    final done = await AppStorage().loadDone(day);
    if (mounted && dayKey(day) == dayKey(_now)) setState(() => _done = done);
  }

  void _toggleDone(Prayer prayer) {
    setState(() {
      if (!_done.remove(prayer.name)) _done.add(prayer.name);
    });
    AppStorage().saveDone(_now, _done);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DayTimes>(
      future: _times,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('تکایە چاوەڕێ بکە...'),
              ],
            ),
          );
        }
        if (snapshot.hasError) return _buildError();
        return _buildDay(snapshot.data!);
      },
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off, size: 56),
          const SizedBox(height: 16),
          const Text('کاتەکان بار نەبوون. ئینتەرنێتەکەت بپشکنە.'),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
            label: const Text('دووبارە هەوڵ بدەرەوە'),
          ),
        ],
      ),
    );
  }

  Widget _buildDay(DayTimes day) {
    final next = nextPrayer(day.prayers, _now);
    final card = NextPrayerCard(
      next: next,
      left: next.time.difference(_now),
      hijriDate: day.hijriDate,
    );
    final tiles = [
      for (final prayer in day.prayers)
        PrayerTile(
          prayer: prayer,
          isNext: prayer == next,
          isDone: _done.contains(prayer.name),
          // A prayer can be ticked only after its time has come.
          onToggle: prayer.time.isAfter(_now)
              ? null
              : () => _toggleDone(prayer),
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [card, const SizedBox(height: 16), ...tiles],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: card,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: tiles,
              ),
            ),
          ],
        );
      },
    );
  }
}
