// One saved tasbih: what was said, how many times, and when.
class TasbihRecord {
  final String text;
  final int count;
  final DateTime time;

  const TasbihRecord({
    required this.text,
    required this.count,
    required this.time,
  });

  factory TasbihRecord.fromJson(Map<String, dynamic> data) => TasbihRecord(
    text: data['text'] as String,
    count: data['count'] as int,
    time: DateTime.parse(data['time'] as String),
  );

  Map<String, dynamic> toJson() => {
    'text': text,
    'count': count,
    'time': time.toIso8601String(),
  };
}
