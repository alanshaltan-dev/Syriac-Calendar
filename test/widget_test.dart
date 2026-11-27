import 'package:flutter_test/flutter_test.dart';
import 'package:syriac_calendar/data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('calendar data loads and Easter 2027 is May 2', () async {
    final data = await CalendarData.load();
    expect(data.year, 2027);
    final easter = data.day(DateTime(2027, 5, 2))!;
    expect(easter.events.first, contains('Easter'));
    expect(easter.readings, isNotEmpty);
    expect(data.isFasting(DateTime(2027, 2, 22)), isTrue); // Fast of Nineveh
  });

  test('every Sunday of 2027 has readings', () async {
    final data = await CalendarData.load();
    var d = DateTime(2027, 1, 3);
    while (d.year == 2027) {
      expect(data.day(d)?.readings, isNotEmpty, reason: keyOf(d));
      d = DateTime(d.year, d.month, d.day + 7);
    }
  });
}
