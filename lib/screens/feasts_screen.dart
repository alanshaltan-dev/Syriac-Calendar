import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'day_view.dart';

class FeastsScreen extends StatefulWidget {
  final CalendarData data;
  const FeastsScreen({super.key, required this.data});

  @override
  State<FeastsScreen> createState() => _FeastsScreenState();
}

class _FeastsScreenState extends State<FeastsScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final q = _q.toLowerCase();
    final days = data.feastDays
        .where((d) => q.isEmpty || d.events.any((e) => e.toLowerCase().contains(q)))
        .toList();

    final items = <Widget>[];
    if (q.isEmpty) {
      items.add(const _Header('Fasts of the Year'));
      for (final f in data.fasts) {
        items.add(Card(
          color: fastTeal.withAlpha(30),
          child: ListTile(
            leading: const FastCross(size: 22),
            title: Text(f.name),
            subtitle: Text(
                '${monthNames[f.start.month - 1]} ${f.start.day} – ${monthNames[f.end.month - 1]} ${f.end.day}\n${f.note}'),
            isThreeLine: true,
          ),
        ));
      }
      items.add(const Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 0),
        child: Text(
            'Days marked with a cross in the calendar are fasting days, including the Wednesdays and Fridays marked in the printed calendar.',
            style: TextStyle(fontSize: 12)),
      ));
    }

    int? lastMonth;
    for (final d in days) {
      if (d.date.month != lastMonth) {
        lastMonth = d.date.month;
        items.add(_Header(monthNames[lastMonth - 1]));
      }
      items.add(Card(
        child: ListTile(
          leading: SizedBox(
            width: 40,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${d.date.day}',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: d.date.weekday == DateTime.sunday ? sundayRed : null)),
                Text(weekdayNames[d.date.weekday - 1].substring(0, 3),
                    style: const TextStyle(fontSize: 11)),
              ],
            ),
          ),
          title: Text(d.events.join('\n')),
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => DayPage(data: data, date: d.date))),
        ),
      ));
    }

    if (days.isEmpty) {
      items.add(const Padding(
          padding: EdgeInsets.all(24), child: Center(child: Text('No matches'))));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Feasts & Saints')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search feasts and saints',
                  border: OutlineInputBorder()),
              onChanged: (v) => setState(() => _q = v.trim()),
            ),
          ),
          Expanded(
              child: ListView(
                  padding: const EdgeInsets.only(bottom: 24), children: items)),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
        child: Text(text.toUpperCase(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                letterSpacing: 1.2, color: Theme.of(context).colorScheme.primary)),
      );
}
