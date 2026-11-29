import 'package:intl/intl.dart';

import 'tokens.g.dart';

/// English house formats. Dates are interpreted as calendar fields. Pass
/// `now` in the same calendar as the date to control year and day comparisons.
abstract final class HouseFormat {
  static const missing = HsFormat.missing;
  static const _locale = 'en_US';

  static String date(
    DateTime? calendar, {
    DateTime? now,
    bool weekday = false,
  }) {
    if (calendar == null) return missing;
    final pattern = now != null && calendar.year != now.year
        ? HsFormat.dateOtherYear
        : weekday
        ? HsFormat.dateWithWeekday
        : HsFormat.date;
    return DateFormat(pattern, _locale).format(calendar);
  }

  static String relativeDate(DateTime? calendar, {required DateTime now}) {
    if (calendar == null) return missing;
    final days = _calendarDay(now).difference(_calendarDay(calendar)).inDays;
    if (days < 0) return date(calendar, now: now);
    if (days == 0) return HsFormat.relative[0];
    if (days == 1) return HsFormat.relative[1];
    return HsFormat.relative[2].replaceAll('{n}', '$days');
  }

  static DateTime _calendarDay(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  static String range(DateTime? start, DateTime? end, {DateTime? now}) {
    if (start == null || end == null) return missing;
    if (_calendarDay(start) == _calendarDay(end)) return date(end, now: now);
    if (start.year == end.year && start.month == end.month) {
      return '${DateFormat('d', _locale).format(start)}'
          '${HsFormat.rangeSeparator}${date(end, now: now)}';
    }
    final reference = start.year == end.year ? now : null;
    final first = reference == null && start.year != end.year
        ? DateFormat(HsFormat.dateOtherYear, _locale).format(start)
        : date(start, now: reference);
    final last = reference == null && start.year != end.year
        ? DateFormat(HsFormat.dateOtherYear, _locale).format(end)
        : date(end, now: reference);
    return '$first${HsFormat.rangeSeparatorSpaced}$last';
  }

  static String time(DateTime? value) => value == null
      ? missing
      : DateFormat(HsFormat.time, _locale).format(value);

  /// Whole minutes, days, or 30-day months for elapsed durations.
  static String duration(Duration? value) {
    if (value == null) return missing;
    final sign = value.isNegative ? '−' : '';
    final magnitude = value.abs();
    final days = magnitude.inDays;
    final hours = magnitude.inHours;
    final minutes = magnitude.inMinutes;
    final String formatted;
    if (days >= 30) {
      formatted = HsFormat.duration[3].replaceAll('{mo}', '${days ~/ 30}');
    } else if (days > 0) {
      formatted = HsFormat.duration[2].replaceAll('{d}', '$days');
    } else if (hours > 0) {
      formatted = HsFormat.duration[0]
          .replaceAll('{h}', '$hours')
          .replaceAll('{m}', '${minutes.remainder(60)}');
    } else {
      formatted = HsFormat.duration[1].replaceAll('{m}', '$minutes');
    }
    return '$sign$formatted';
  }

  /// Add [unit] only when the count is present. Supply the appropriate
  /// singular or plural form at the call site.
  static String count(int? value, {String? unit}) {
    if (value == null) return missing;
    final formatted = value.abs() >= HsFormat.groupingFrom
        ? NumberFormat.decimalPattern(_locale).format(value)
        : '$value';
    return unit == null ? formatted : '$formatted $unit';
  }

  /// A percent in percentage points. For example, 91 produces 91%.
  static String percent(num? value) =>
      value == null || !value.isFinite ? missing : '${value.round()}%';

  static String physical(num? value, String unit, {int? fractionDigits}) {
    if (value == null || !value.isFinite) return missing;
    final formatter = NumberFormat('0.#########', _locale);
    if (fractionDigits != null) {
      formatter
        ..minimumFractionDigits = fractionDigits
        ..maximumFractionDigits = fractionDigits;
    }
    return '${formatter.format(value)} $unit';
  }

  static String score(num? value) =>
      value == null || !value.isFinite ? missing : '${value.round()}';

  static String facts(Iterable<String> values) =>
      values.join(HsFormat.factSeparator);
}
