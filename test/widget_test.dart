import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:raman/main.dart';
import 'package:raman/models/prayer.dart';
import 'package:raman/models/zhikr_categories.dart';
import 'package:raman/services/times_service.dart';
import 'package:raman/utils/format.dart';
import 'package:raman/utils/qibla.dart';
import 'package:shared_preferences/shared_preferences.dart';

final answer = jsonEncode({
  'data': {
    'timings': {
      'Fajr': '05:32 (+03)',
      'Dhuhr': '12:06',
      'Asr': '14:41',
      'Maghrib': '17:02',
      'Isha': '18:27',
    },
    'date': {
      'hijri': {
        'day': '19',
        'month': {'ar': 'رَجَب'},
        'year': '1448',
      },
    },
  },
});

http.Response good() => http.Response.bytes(utf8.encode(answer), 200);

void main() {
  var now = DateTime(2026, 12, 29, 13);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 12, 29, 13);
  });

  Widget app(Future<http.Response> Function(http.Request) handler) => RamanApp(
    timesService: TimesService(client: MockClient(handler)),
    clock: () => now,
  );

  test('after Isha the next prayer is tomorrow at Fajr', () {
    final prayers = [
      Prayer(name: 'f', time: DateTime(2026, 12, 31, 5, 32)),
      Prayer(name: 'i', time: DateTime(2026, 12, 31, 18, 27)),
    ];
    final next = nextPrayer(prayers, DateTime(2026, 12, 31, 20));
    expect(next.time, DateTime(2027, 1, 1, 5, 32));
  });

  test('formats midnight and noon', () {
    expect(formatTime(DateTime(2026, 1, 1, 0, 5)), '١٢:٠٥');
    expect(formatTime(DateTime(2026, 1, 1, 12, 6)), '١٢:٠٦');
  });

  test('qibla from Erbil is a little west of south', () {
    expect(qiblaBearing(36.191, 44.009), closeTo(195, 1));
  });

  testWidgets('shows times, countdown, and asks the API correctly', (t) async {
    late Uri url;
    await t.pumpWidget(
      app((r) async {
        url = r.url;
        return good();
      }),
    );
    await t.pumpAndSettle();
    expect(url.path, '/v1/timings/29-12-2026');
    expect(find.text('٠١:٤١:٠٠'), findsOneWidget);
    now = now.add(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('٠١:٤٠:٥٩'), findsOneWidget);
  });

  testWidgets('no internet, then Retry works', (t) async {
    var online = false;
    await t.pumpWidget(
      app((r) async {
        if (!online) throw http.ClientException('offline');
        return good();
      }),
    );
    await t.pumpAndSettle();
    expect(find.text('دووبارە هەوڵ بدەرەوە'), findsOneWidget);
    online = true;
    await t.tap(find.text('دووبارە هەوڵ بدەرەوە'));
    await t.pumpAndSettle();
    expect(find.text('بانگی داهاتوو'), findsOneWidget);
  });

  testWidgets('todays times open again without internet', (t) async {
    await t.pumpWidget(app((r) async => good()));
    await t.pumpAndSettle();
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(app((r) async => throw http.ClientException('offline')));
    await t.pumpAndSettle();
    expect(find.text('بانگی داهاتوو'), findsOneWidget);
  });

  testWidgets('a new day clears ticks and downloads again', (t) async {
    var calls = 0;
    await t.pumpWidget(
      app((r) async {
        calls++;
        return good();
      }),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('نیوەڕۆ'));
    await t.pump();
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    now = DateTime(2026, 12, 30, 0, 0, 1);
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(calls, 2);
    expect(find.byIcon(Icons.check_circle), findsNothing);
  });

  testWidgets('only past prayers can be ticked; progress counts them', (
    t,
  ) async {
    await t.pumpWidget(app((r) async => good()));
    await t.pumpAndSettle();
    await t.tap(find.text('نیوەڕۆ'));
    await t.tap(find.text('مەغریب'));
    await t.pumpAndSettle();
    await t.tap(find.text('پێشکەوتن'));
    await t.pumpAndSettle();
    expect(find.text('١ / ٣٥'), findsOneWidget);
  });

  testWidgets('tasbih stops at the end, is saved, and resets', (t) async {
    await t.pumpWidget(app((r) async => good()));
    await t.pumpAndSettle();
    await t.tap(find.text('زیکرەکان'));
    await t.pumpAndSettle();
    await t.tap(find.text('زیکری دوای نوێژ'));
    await t.pumpAndSettle();
    await t.tap(find.text('٣×'));
    await t.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await t.tap(find.byKey(const Key('tasbih')));
      await t.pump();
    }
    expect(find.text('٣ / ٣'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('٣×'));
    await t.pumpAndSettle();
    expect(find.text('٣ / ٣'), findsOneWidget);
    await t.tap(find.text('سفرکردنەوە'));
    await t.pumpAndSettle();
    expect(find.text('٠ / ٣'), findsOneWidget);
  });

  test('every zhikr is saved under its own number', () {
    final keys = [
      for (final category in zhikrCategories)
        for (var i = 0; i < category.zhikrs.length; i++) category.firstKey + i,
    ];
    expect(keys.toSet().length, keys.length);
    // 100 to 199 belong to the free tasbih.
    expect(keys.where((key) => key >= 100 && key < 200), isEmpty);
  });

  testWidgets('reset all clears only the counts of its category', (t) async {
    SharedPreferences.setMockInitialValues({'count_0': 2, 'count_600': 1});
    await t.pumpWidget(app((r) async => good()));
    await t.pumpAndSettle();
    await t.tap(find.text('زیکرەکان'));
    await t.pumpAndSettle();
    await t.tap(find.text('زیکری دوای نوێژ'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.refresh));
    await t.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('count_0'), 0);
    expect(prefs.getInt('count_600'), 1);
  });

  testWidgets('choosing a city loads and remembers it', (t) async {
    final latitudes = <String?>[];
    await t.pumpWidget(
      app((r) async {
        latitudes.add(r.url.queryParameters['latitude']);
        return good();
      }),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('هەولێر'));
    await t.pumpAndSettle();
    await t.tap(find.text('دهۆک'));
    await t.pumpAndSettle();
    expect(latitudes, ['36.191', '36.867']);
    expect((await SharedPreferences.getInstance()).getInt('city'), 2);
  });

  testWidgets('small phone with big text has no overflow', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await t.pumpWidget(app((r) async => good()));
    await t.pumpAndSettle();
    for (final tab in ['بانگ', 'زیکرەکان', 'پێشکەوتن']) {
      await t.tap(find.text(tab));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }
  });
}
