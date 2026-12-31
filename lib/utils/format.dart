// 125 -> ١٢٥
String kurdishDigits(Object value) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return value.toString().replaceAllMapped(
    RegExp('[0-9]'),
    (match) => digits[int.parse(match[0]!)],
  );
}

String _two(int number) => number.toString().padLeft(2, '0');

// 17:05 -> ٥:٠٥
String formatTime(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  return kurdishDigits('$hour:${_two(time.minute)}');
}

String formatCountdown(Duration left) {
  return kurdishDigits(
    '${_two(left.inHours)}:${_two(left.inMinutes % 60)}:${_two(left.inSeconds % 60)}',
  );
}

// 2026-12-29: used as a key when saving.
String dayKey(DateTime day) =>
    '${day.year}-${_two(day.month)}-${_two(day.day)}';
