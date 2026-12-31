import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/tasbih_record.dart';
import '../utils/format.dart';

// Saves everything the app remembers on the phone.
class AppStorage {
  Future<int> loadCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('city') ?? 0;
  }

  Future<void> saveCity(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('city', index);
  }

  Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('dark') ?? false;
  }

  Future<void> saveDarkMode(bool dark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark', dark);
  }

  Future<Set<String>> loadDone(DateTime day) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('done_${dayKey(day)}') ?? []).toSet();
  }

  Future<void> saveDone(DateTime day, Set<String> names) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('done_${dayKey(day)}', names.toList());
  }

  Future<int> loadCount(int zhikr) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('count_$zhikr') ?? 0;
  }

  Future<void> saveCount(int zhikr, int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('count_$zhikr', count);
  }

  Future<List<TasbihRecord>> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    return [
      for (final record in prefs.getStringList('tasbihat') ?? <String>[])
        TasbihRecord.fromJson(jsonDecode(record)),
    ];
  }

  // The newest one goes first.
  Future<void> addRecord(TasbihRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('tasbihat', [
      jsonEncode(record.toJson()),
      ...prefs.getStringList('tasbihat') ?? <String>[],
    ]);
  }
}
