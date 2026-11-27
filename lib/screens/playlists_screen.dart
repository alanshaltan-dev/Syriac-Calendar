import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'day_view.dart';

/// Every Sunday's YouTube playlist, grouped by church season.
class PlaylistsScreen extends StatefulWidget {
  final CalendarData data;
  const PlaylistsScreen({super.key, required this.data});

  @override
  State<PlaylistsScreen> createState() => _PlaylistsScreenState();
}

class _PlaylistsScreenState extends State<PlaylistsScreen> {
  String _q = '';

  String _title(DayInfo d) =>
      d.events.isNotEmpty ? d.events.first : 'Sunday';

  void _open(DayInfo d) => Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DayPage(data: widget.data, date: d.date)));

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final today = dateOnly(DateTime.now());
    final q = _q.toLowerCase();
    final sundays = data.sundays;
    final next = data.nextPlaylistDay(data.clampToYear(today));
    final withPlaylist = sundays.where((d) => d.playlist != null).length;

    final items = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: TextField(
          decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search Sundays, e.g. Lent, Easter',
              border: OutlineInputBorder()),
          onChanged: (v) => setState(() => _q = v.trim()),
        ),
      ),
    ];

    if (q.isEmpty && next != null) {
      final isToday = keyOf(next.date) == keyOf(today);
      items.add(const _Header('This Sunday'));
      items.add(Card(
        color: const Color(0xFFFFEBEE),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: const _PlayThumb(size: 56),
          title: Text(_title(next),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(
              '${isToday ? 'Today • ' : ''}${fmtDate(next.date)}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(next),
        ),
      ));
    }

    var shown = 0;
    for (final season in data.seasons) {
      final list = sundays
          .where((d) =>
              !d.date.isBefore(season.start) &&
              !d.date.isAfter(season.end) &&
              (q.isEmpty ||
                  _title(d).toLowerCase().contains(q) ||
                  season.name.toLowerCase().contains(q) ||
                  monthNames[d.date.month - 1].toLowerCase().contains(q)))
          .toList();
      if (list.isEmpty) continue;
      shown += list.length;
      items.add(_Header(season.name, count: list.length));
      for (final d in list) {
        final has = d.playlist != null;
        final past = d.date.isBefore(today);
        items.add(Card(
          child: ListTile(
            leading: has ? const _PlayThumb(size: 40) : const _PlayThumb(size: 40, enabled: false),
            title: Text(_title(d),
                style: TextStyle(
                    color: past ? Theme.of(context).hintColor : null,
                    fontWeight: FontWeight.w500)),
            subtitle: Text(has
                ? '${monthNames[d.date.month - 1]} ${d.date.day}'
                : '${monthNames[d.date.month - 1]} ${d.date.day} • Playlist not added yet'),
            trailing: has ? const Icon(Icons.chevron_right) : null,
            onTap: () => _open(d),
          ),
        ));
      }
    }

    if (shown == 0) {
      items.add(const Padding(
          padding: EdgeInsets.all(24), child: Center(child: Text('No matches'))));
    } else if (q.isEmpty) {
      items.add(Padding(
        padding: const EdgeInsets.all(20),
        child: Text('$withPlaylist of ${sundays.length} Sundays have a playlist.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall),
      ));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Sunday Playlists')),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: items),
    );
  }
}

class _PlayThumb extends StatelessWidget {
  final double size;
  final bool enabled;
  const _PlayThumb({required this.size, this.enabled = true});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size * 0.7,
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFFFF0000) : Colors.grey.shade400,
          borderRadius: BorderRadius.circular(size * 0.2),
        ),
        child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: size * 0.5),
      );
}

class _Header extends StatelessWidget {
  final String text;
  final int? count;
  const _Header(this.text, {this.count});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
        child: Row(
          children: [
            Expanded(
              child: Text(text.toUpperCase(),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      letterSpacing: 1.2, color: churchRed)),
            ),
            if (count != null)
              Text('$count', style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      );
}
