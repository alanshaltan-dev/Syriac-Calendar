import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'day_view.dart';
import 'icon_viewer.dart';

class CalendarScreen extends StatefulWidget {
  final CalendarData data;
  const CalendarScreen({super.key, required this.data});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final PageController _pages;
  late int _month;

  @override
  void initState() {
    super.initState();
    _month = widget.data.clampToYear(DateTime.now()).month;
    _pages = PageController(initialPage: _month - 1);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final m = _month + delta;
    if (m < 1 || m > 12) return;
    _pages.animateToPage(m - 1,
        duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    return Scaffold(
      appBar: AppBar(
        title: Text('${monthNames[_month - 1]} ${data.year}'),
        leading: IconButton(
            icon: const Icon(Icons.chevron_left), onPressed: () => _go(-1)),
        actions: [
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => _go(1)),
        ],
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: 12,
        onPageChanged: (i) => setState(() => _month = i + 1),
        itemBuilder: (context, i) => _MonthPage(data: data, month: i + 1),
      ),
    );
  }
}

class _MonthPage extends StatelessWidget {
  final CalendarData data;
  final int month;
  const _MonthPage({required this.data, required this.month});

  @override
  Widget build(BuildContext context) {
    final first = DateTime(data.year, month, 1);
    final daysInMonth = DateTime(data.year, month + 1, 0).day;
    final leading = first.weekday % 7; // Sunday-first grid
    final cells = leading + daysInMonth;
    final rows = (cells / 7).ceil();
    final saint = data.saintFor(month);
    final today = keyOf(DateTime.now());

    // Fast periods that touch this month
    final fasts = data.fasts
        .where((f) =>
            (f.start.month <= month && f.end.month >= month) &&
            f.start.year == data.year)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
      children: [
        ListTile(
          leading: GestureDetector(
            onTap: () => showIcon(context, saint.image, saint.name),
            child: CircleAvatar(backgroundImage: AssetImage(saint.image), radius: 24),
          ),
          title: Text(saint.name),
          subtitle: const Text('Tap the icon to view it'),
        ),
        Row(
          children: [
            for (final w in ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'])
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(w,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: w == 'Sun' ? sundayRed : null)),
                  ),
                ),
              ),
          ],
        ),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: _cell(context, r * 7 + c - leading + 1, daysInMonth, today),
                ),
            ],
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          alignment: WrapAlignment.center,
          children: const [
            _Legend(color: feastPink, label: 'Feast / saint'),
            Row(mainAxisSize: MainAxisSize.min, children: [
              FastCross(size: 12),
              SizedBox(width: 4),
              Text('Fasting day', style: TextStyle(fontSize: 12)),
            ]),
            _Legend(color: churchRed, label: 'Readings'),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.play_circle_fill, size: 10, color: Color(0xFFFF0000)),
              SizedBox(width: 4),
              Text('Playlist', style: TextStyle(fontSize: 12)),
            ]),
          ],
        ),
        for (final f in fasts)
          Card(
            color: fastTeal.withAlpha(30),
            child: ListTile(
              leading: const FastCross(size: 22),
              title: Text(f.name),
              subtitle: Text(
                  '${monthNames[f.start.month - 1]} ${f.start.day} – ${monthNames[f.end.month - 1]} ${f.end.day} • ${f.note}'),
            ),
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, int day, int daysInMonth, String today) {
    if (day < 1 || day > daysInMonth) return const SizedBox(height: 64);
    final date = DateTime(data.year, month, day);
    final info = data.day(date);
    final isSunday = date.weekday == DateTime.sunday;
    final isToday = keyOf(date) == today;
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DayPage(data: data, date: date))),
      child: Container(
        height: 64,
        margin: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          color: info?.hasFeast == true
              ? feastPink.withAlpha(22)
              : scheme.surfaceContainerHighest.withAlpha(90),
          borderRadius: BorderRadius.circular(8),
          border: isToday ? Border.all(color: churchRed, width: 2) : null,
        ),
        child: Stack(
          children: [
            if (info?.fast == true)
              const Positioned(top: 5, right: 6, child: FastCross(size: 13)),
            Center(
              child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$day',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isSunday ? sundayRed : null)),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (info?.hasFeast == true) const _Dot(feastPink),
                if (info?.readings.isNotEmpty == true) const _Dot(churchRed),
                if (info?.playlist != null)
                  const Icon(Icons.play_circle_fill, size: 9, color: Color(0xFFFF0000)),
              ],
            ),
          ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  const _Dot(this.color);
  @override
  Widget build(BuildContext context) => Container(
        width: 6,
        height: 6,
        margin: const EdgeInsets.symmetric(horizontal: 1.5),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Dot(color),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      );
}
