import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'day_view.dart';
import 'icon_viewer.dart';
import 'playlist_page.dart';

class TodayScreen extends StatefulWidget {
  final CalendarData data;
  const TodayScreen({super.key, required this.data});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    _date = widget.data.clampToYear(DateTime.now());
  }

  void _shift(int days) {
    final next = DateTime(_date.year, _date.month, _date.day + days);
    if (next.isBefore(widget.data.first) || next.isAfter(widget.data.last)) return;
    setState(() => _date = next);
  }

  Future<void> _pick() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: widget.data.first,
      lastDate: widget.data.last,
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final now = dateOnly(DateTime.now());
    final isToday = keyOf(now) == keyOf(_date);
    final saint = data.saintFor(_date.month);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Syriac Orthodox Calendar ${data.year}'),
        actions: [
          IconButton(
              tooltip: 'Go to today',
              icon: const Icon(Icons.restore),
              onPressed: () => setState(() => _date = data.clampToYear(now))),
          IconButton(
              tooltip: 'Pick a date',
              icon: const Icon(Icons.event),
              onPressed: _pick),
        ],
      ),
      body: GestureDetector(
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v < -200) _shift(1);
          if (v > 200) _shift(-1);
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (now.isBefore(data.first))
              _Banner('The ${data.year} calendar begins on January 1, ${data.year}. '
                  'Showing the first day until then.'),
            if (now.isAfter(data.last))
              _Banner('The ${data.year} calendar has ended. '
                  'Update the app for the ${data.year + 1} calendar.'),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFFF6C58F), Color(0xFFFDF3E3), Color(0xFF9FD8DC)],
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => showIcon(context, saint.image, saint.name),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                      child: Image.asset(saint.image, width: 110, height: 132, fit: BoxFit.cover),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isToday)
                            Text('TODAY',
                                style: theme.textTheme.labelMedium?.copyWith(
                                    color: churchRed, letterSpacing: 1.5)),
                          Text(weekdayNames[_date.weekday - 1],
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(color: Colors.black87)),
                          Text('${monthNames[_date.month - 1]} ${_date.day}',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                  color: _date.weekday == DateTime.sunday
                                      ? sundayRed
                                      : Colors.black87,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('Apostle of the month: ${saint.name}',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: Colors.black54)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                    onPressed: () => _shift(-1),
                    icon: const Icon(Icons.chevron_left),
                    label: const Text('Previous day')),
                TextButton.icon(
                    onPressed: () => _shift(1),
                    icon: const Icon(Icons.chevron_right),
                    label: const Text('Next day')),
              ],
            ),
            DayView(data: data, date: _date),
            if (data.day(_date)?.playlist == null)
              Builder(builder: (context) {
                final next = data.nextPlaylistDay(_date);
                if (next == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: PlaylistCard(
                      data: data,
                      day: next,
                      label:
                          'Next Sunday playlist – ${monthNames[next.date.month - 1]} ${next.date.day}'),
                );
              }),
            _UpcomingFeasts(data: data, from: _date),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  final String text;
  const _Banner(this.text);
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: iconGold.withAlpha(40), borderRadius: BorderRadius.circular(12)),
        child: Text(text),
      );
}

class _UpcomingFeasts extends StatelessWidget {
  final CalendarData data;
  final DateTime from;
  const _UpcomingFeasts({required this.data, required this.from});

  @override
  Widget build(BuildContext context) {
    final upcoming =
        data.feastDays.where((d) => d.date.isAfter(from)).take(4).toList();
    if (upcoming.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
          child: Text('COMING UP',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  letterSpacing: 1.2,
                  color: Theme.of(context).colorScheme.primary)),
        ),
        for (final d in upcoming)
          Card(
            child: ListTile(
              leading: _DateBadge(d.date),
              title: Text(d.events.first),
              subtitle: d.events.length > 1 ? Text(d.events.skip(1).join(' • ')) : null,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => DayPage(data: data, date: d.date))),
            ),
          ),
      ],
    );
  }
}

class _DateBadge extends StatelessWidget {
  final DateTime d;
  const _DateBadge(this.d);
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 44,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(monthNames[d.month - 1].substring(0, 3).toUpperCase(),
                style: const TextStyle(fontSize: 11, color: churchRed)),
            Text('${d.day}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      );
}
