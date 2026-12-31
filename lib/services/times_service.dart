import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';
import '../models/day_times.dart';
import '../utils/format.dart';

// Downloads prayer times, and keeps today's times for when there is no internet.
class TimesService {
  final http.Client _client;

  TimesService({http.Client? client}) : _client = client ?? http.Client();

  Future<DayTimes> fetchTimes(City city, DateTime day) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'times_${city.name}';
    final savedDay = prefs.getString('${key}_day');
    final saved = prefs.getString(key);
    if (saved != null && savedDay == dayKey(day)) {
      return DayTimes.fromJson(jsonDecode(saved), day);
    }

    final date = dayKey(day).split('-').reversed.join('-');
    final url = Uri.https('api.aladhan.com', '/v1/timings/$date', {
      'latitude': '${city.latitude}',
      'longitude': '${city.longitude}',
      'method': '3', // Muslim World League
      'timezonestring': 'Asia/Baghdad',
    });
    final response = await _client
        .get(url)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Server error ${response.statusCode}');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes))['data'];
    final times = DayTimes.fromJson(data, day);
    await prefs.setString(key, jsonEncode(data));
    await prefs.setString('${key}_day', dayKey(day));
    return times;
  }
}
