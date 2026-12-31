import 'prayer.dart';

// The prayers of one day, with its Hijri date.
class DayTimes {
  final List<Prayer> prayers;
  final String hijriDate;

  const DayTimes({required this.prayers, required this.hijriDate});

  // Reads the "data" part of the API answer.
  factory DayTimes.fromJson(Map<String, dynamic> data, DateTime day) {
    final timings = data['timings'] as Map<String, dynamic>;
    final hijri = data['date']['hijri'] as Map<String, dynamic>;
    final prayers = <Prayer>[];
    for (final entry in prayerNames.entries) {
      // "05:32", or sometimes "05:32 (+03)".
      final parts = (timings[entry.key] as String).split(' ').first.split(':');
      prayers.add(
        Prayer(
          name: entry.value,
          time: DateTime(
            day.year,
            day.month,
            day.day,
            int.parse(parts[0]),
            int.parse(parts[1]),
          ),
        ),
      );
    }
    return DayTimes(
      prayers: prayers,
      hijriDate: '${hijri['day']} ${hijri['month']['ar']} ${hijri['year']}',
    );
  }
}
