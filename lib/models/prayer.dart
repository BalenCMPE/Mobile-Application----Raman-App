// One of the five daily prayers.
class Prayer {
  final String name;
  final DateTime time;

  const Prayer({required this.name, required this.time});
}

// The API uses the English names, the app shows the Kurdish ones.
const Map<String, String> prayerNames = {
  'Fajr': 'بەیانی',
  'Dhuhr': 'نیوەڕۆ',
  'Asr': 'عەسر',
  'Maghrib': 'مەغریب',
  'Isha': 'عیشا',
};

// The next prayer after [now]. After Isha it is tomorrow's Fajr. That uses
// today's Fajr time, which is at most a minute or two different.
Prayer nextPrayer(List<Prayer> prayers, DateTime now) {
  for (final prayer in prayers) {
    if (prayer.time.isAfter(now)) return prayer;
  }
  final fajr = prayers.first;
  return Prayer(
    name: fajr.name,
    time: DateTime(
      fajr.time.year,
      fajr.time.month,
      fajr.time.day + 1,
      fajr.time.hour,
      fajr.time.minute,
    ),
  );
}
