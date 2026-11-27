import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'sunday_player.dart';

/// Everything the printed calendar says about one day.
class DayView extends StatefulWidget {
  final CalendarData data;
  final DateTime date;
  const DayView({super.key, required this.data, required this.date});

  @override
  State<DayView> createState() => _DayViewState();
}

class _DayViewState extends State<DayView> {
  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final date = widget.date;
    final info = data.day(date);
    final period = data.fastPeriod(date);
    final fasting = data.isFasting(date);
    final theme = Theme.of(context);

    final children = <Widget>[];

    if (fasting || period != null) {
      children.add(Card(
        color: fastTeal.withAlpha(30),
        child: ListTile(
          leading: const FastCross(size: 22),
          title: Text(period?.name ?? 'Fasting day',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(period != null
              ? '${period.note}\n${monthNames[period.start.month - 1]} ${period.start.day} – ${monthNames[period.end.month - 1]} ${period.end.day}'
              : 'Marked as a fasting day in the calendar'),
          isThreeLine: period != null,
        ),
      ));
    }

    final playlist = info?.playlist;

    if (info != null && info.events.isNotEmpty) {
      children.add(_SectionTitle('Feasts & Commemorations'));
      for (final e in info.events) {
        children.add(Card(
          child: ListTile(
            leading: const Icon(Icons.brightness_7, color: iconGold),
            title: Text(e,
                style: const TextStyle(color: feastPink, fontWeight: FontWeight.w600)),
          ),
        ));
      }
    }

    if (info != null && info.readings.isNotEmpty) {
      children.add(_SectionTitle('Scripture Readings'));
      const labels = ['Catholic Epistle / Acts', 'Epistle of St. Paul', 'Holy Gospel'];
      for (var i = 0; i < info.readings.length; i++) {
        final isGospel = i == info.readings.length - 1;
        children.add(Card(
          child: ListTile(
            leading: Icon(isGospel ? Icons.auto_stories : Icons.menu_book,
                color: churchRed),
            title: Text(info.readings[i],
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: isGospel ? FontWeight.bold : null)),
            subtitle: info.readings.length == 3 ? Text(labels[i]) : null,
          ),
        ));
      }
    }

    if (info != null && playlist != null) {
      children.add(_SectionTitle('Sunday Playlist'));
      children.add(SundayPlayer(key: ValueKey(playlist), day: info));
    }

    if (info != null && info.civil.isNotEmpty) {
      children.add(_SectionTitle('Holidays'));
      for (final c in info.civil) {
        children.add(Card(
          child: ListTile(leading: const Icon(Icons.flag_outlined), title: Text(c)),
        ));
      }
    }

    if (children.isEmpty) {
      children.add(Padding(
        padding: const EdgeInsets.all(24),
        child: Text('No feasts or readings are listed for this day.',
            textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
      ));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        child: Text(text.toUpperCase(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                letterSpacing: 1.2, color: Theme.of(context).colorScheme.primary)),
      );
}

/// Full-screen page for one day (opened from the calendar or feast list).
class DayPage extends StatelessWidget {
  final CalendarData data;
  final DateTime date;
  const DayPage({super.key, required this.data, required this.date});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${monthNames[date.month - 1]} ${date.day}')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(fmtDate(date),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge),
          ),
          DayView(data: data, date: date),
        ],
      ),
    );
  }
}
