import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:house_style/house_style.dart';

void main() {
  final now = DateTime(2026, 10, 24, 8);
  test('formats every example in the source token table', () {
    final source = jsonDecode(File('../tokens.json').readAsStringSync());
    final examples = source['format']['examples'] as Map<String, dynamic>;
    final actual = {
      'Sat 24 Oct': HouseFormat.date(now, weekday: true),
      '24 Oct': HouseFormat.date(now),
      '24 Oct 2025': HouseFormat.date(DateTime(2025, 10, 24), now: now),
      '18–24 Oct': HouseFormat.range(DateTime(2026, 10, 18), now),
      '28 Oct – 3 Nov': HouseFormat.range(
        DateTime(2026, 10, 28),
        DateTime(2026, 11, 3),
      ),
      '07:15': HouseFormat.time(DateTime(2026, 10, 24, 7, 15)),
      '7h 52m': HouseFormat.duration(const Duration(hours: 7, minutes: 52)),
      '45m': HouseFormat.duration(const Duration(minutes: 45)),
      '11,113 reviews': HouseFormat.count(11113, unit: 'reviews'),
      '91%': HouseFormat.percent(91),
      '5.63 km': HouseFormat.physical(5.63, 'km'),
    };
    expect(actual.keys, unorderedEquals(examples.keys));
    for (final entry in actual.entries) {
      expect(entry.value, entry.key, reason: '${examples[entry.key]}');
    }
  });

  test('relative dates compare calendar days without elapsed hours', () {
    expect(
      HouseFormat.relativeDate(DateTime.utc(2026, 10, 24, 23), now: now),
      'Today',
    );
    expect(
      HouseFormat.relativeDate(DateTime.utc(2026, 10, 23, 23), now: now),
      'Yesterday',
    );
    expect(
      HouseFormat.relativeDate(DateTime(2026, 9, 18), now: now),
      '36 days ago',
    );
    expect(
      HouseFormat.relativeDate(DateTime(2026, 10, 25), now: now),
      '25 Oct',
    );
  });

  test(
    'long durations, grouping, zero and score are distinct from missing',
    () {
      expect(HouseFormat.duration(const Duration(days: 3)), '3d');
      expect(HouseFormat.duration(const Duration(days: 65)), '2mo');
      expect(HouseFormat.count(9999), '9999');
      expect(HouseFormat.count(10000), '10,000');
      expect(HouseFormat.count(0), '0');
      expect(HouseFormat.score(95), '95');
    },
  );

  test('every number formatter returns an en dash for absent values', () {
    for (final result in [
      HouseFormat.count(null, unit: 'entries'),
      HouseFormat.percent(null),
      HouseFormat.score(null),
      HouseFormat.physical(null, 'km'),
      HouseFormat.duration(null),
    ]) {
      expect(result, '–');
    }
  });

  test('date forms never contain slashes, ISO dates or commas', () {
    final forbidden = RegExp(r'[/,]|\d{4}-\d{2}-\d{2}');
    for (var offset = -400; offset <= 400; offset++) {
      final day = DateTime.utc(2026, 10, 24 + offset);
      for (final result in [
        HouseFormat.date(day, now: now),
        HouseFormat.date(day, now: now, weekday: true),
        HouseFormat.time(day),
        HouseFormat.relativeDate(day, now: now),
        HouseFormat.range(day, day.add(const Duration(days: 8)), now: now),
      ]) {
        expect(result, isNot(matches(forbidden)));
      }
    }
    expect(
      HouseFormat.range(DateTime(2025, 12, 30), DateTime(2026, 1, 2)),
      '30 Dec 2025 – 2 Jan 2026',
    );
  });
}
