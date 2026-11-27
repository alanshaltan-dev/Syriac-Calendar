import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];
const weekdayNames = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
];

String fmtDate(DateTime d) =>
    '${weekdayNames[d.weekday - 1]}, ${monthNames[d.month - 1]} ${d.day}, ${d.year}';

String keyOf(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class DayInfo {
  final DateTime date;
  final List<String> readings;
  final List<String> events;
  final List<String> civil;
  final bool fast;

  /// YouTube playlist id for this day (Sundays), or null.
  final String? playlist;

  DayInfo(this.date, this.readings, this.events, this.civil, this.fast,
      [this.playlist]);

  factory DayInfo.fromJson(Map<String, dynamic> j) => DayInfo(
        DateTime.parse(j['date'] as String),
        List<String>.from(j['readings'] as List),
        List<String>.from(j['events'] as List),
        List<String>.from(j['civil'] as List),
        j['fast'] as bool,
        j['playlist'] as String?,
      );

  bool get hasFeast => events.isNotEmpty;

  String? get playlistUrl =>
      playlist == null ? null : 'https://www.youtube.com/playlist?list=$playlist';
}

class FastPeriod {
  final String name;
  final DateTime start;
  final DateTime end;
  final String note;

  FastPeriod(this.name, this.start, this.end, this.note);

  bool contains(DateTime d) {
    final x = dateOnly(d);
    return !x.isBefore(start) && !x.isAfter(end);
  }
}

class SundaySeason {
  final String name;
  final DateTime start;
  final DateTime end;
  SundaySeason(this.name, this.start, this.end);
}

class MonthSaint {
  final int month;
  final String name;
  final String image;
  MonthSaint(this.month, this.name, this.image);
}

class Diocese {
  final Map<String, dynamic> j;
  Diocese(this.j);
  String get name => j['name'];
  String get bishop => j['bishop'];
  String get role => j['role'];
  String get address => j['address'];
  String get tel => j['tel'];
  String get fax => j['fax'];
  String get email => j['email'];
  String get web => j['web'];
}

class CalendarData {
  final int year;
  final String title;
  final String theme;
  final Map<String, DayInfo> _days;
  final List<FastPeriod> fasts;
  final List<SundaySeason> seasons;
  final List<MonthSaint> saints;
  final List<MapEntry<String, String>> verses;
  final List<String> versesFooter;
  final List<Diocese> dioceses;
  final int nextYear;
  final List<MapEntry<String, String>> nextYearDates;
  final Map<String, dynamic> credits;

  CalendarData._(
      this.year,
      this.title,
      this.theme,
      this._days,
      this.fasts,
      this.seasons,
      this.saints,
      this.verses,
      this.versesFooter,
      this.dioceses,
      this.nextYear,
      this.nextYearDates,
      this.credits);

  static Future<CalendarData> load() async {
    final raw = await rootBundle.loadString('assets/calendar_2027.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final days = <String, DayInfo>{};
    for (final d in j['days'] as List) {
      final info = DayInfo.fromJson(d as Map<String, dynamic>);
      days[keyOf(info.date)] = info;
    }
    return CalendarData._(
      j['year'] as int,
      j['title'] as String,
      j['theme'] as String,
      days,
      [
        for (final f in j['fasts'] as List)
          FastPeriod(f['name'], DateTime.parse(f['start']),
              DateTime.parse(f['end']), f['note'])
      ],
      [
        for (final s in j['sundaySeasons'] as List)
          SundaySeason(s['name'], DateTime.parse(s['start']), DateTime.parse(s['end']))
      ],
      [
        for (final s in j['monthSaints'] as List)
          MonthSaint(s['month'], s['name'], s['image'])
      ],
      [
        for (final v in j['emergencyVerses'] as List)
          MapEntry(v['need'] as String, v['ref'] as String)
      ],
      List<String>.from(j['emergencyFooter'] as List),
      [for (final d in j['dioceses'] as List) Diocese(d)],
      j['nextYear']['year'] as int,
      [
        for (final p in j['nextYear']['dates'] as List)
          MapEntry(p[0] as String, p[1] as String)
      ],
      Map<String, dynamic>.from(j['credits'] as Map),
    );
  }

  DateTime get first => DateTime(year, 1, 1);
  DateTime get last => DateTime(year, 12, 31);

  DayInfo? day(DateTime d) => _days[keyOf(d)];

  bool isFasting(DateTime d) => day(d)?.fast ?? false;

  FastPeriod? fastPeriod(DateTime d) {
    for (final f in fasts) {
      if (f.contains(d)) return f;
    }
    return null;
  }

  /// Every Sunday of the year, in order.
  List<DayInfo> get sundays {
    final list = _days.values
        .where((d) => d.date.weekday == DateTime.sunday)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  /// The next day on or after [from] that has a playlist.
  DayInfo? nextPlaylistDay(DateTime from) {
    final list = _days.values
        .where((d) => d.playlist != null && !d.date.isBefore(dateOnly(from)))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return list.isEmpty ? null : list.first;
  }

  MonthSaint saintFor(int month) => saints[month - 1];

  /// Today if it is inside the calendar year, otherwise the nearest day of it.
  DateTime clampToYear(DateTime d) {
    final x = dateOnly(d);
    if (x.isBefore(first)) return first;
    if (x.isAfter(last)) return last;
    return x;
  }

  /// Every day that has a church feast or commemoration, in date order.
  List<DayInfo> get feastDays {
    final list = _days.values.where((d) => d.events.isNotEmpty).toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }
}
