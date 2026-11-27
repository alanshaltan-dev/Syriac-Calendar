import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';

/// The "Emergency Phone Numbers" pages of the calendar.
class BibleHelpScreen extends StatefulWidget {
  final CalendarData data;
  const BibleHelpScreen({super.key, required this.data});

  @override
  State<BibleHelpScreen> createState() => _BibleHelpScreenState();
}

class _BibleHelpScreenState extends State<BibleHelpScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final q = _q.toLowerCase();
    final verses = widget.data.verses
        .where((v) =>
            q.isEmpty ||
            v.key.toLowerCase().contains(q) ||
            v.value.toLowerCase().contains(q))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Phone Numbers')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'How are you feeling? e.g. worry, fear, hope',
                  border: OutlineInputBorder()),
              onChanged: (v) => setState(() => _q = v.trim()),
            ),
          ),
          for (final v in verses)
            Card(
              child: ListTile(
                leading: const Icon(Icons.call, color: churchRed),
                title: Text(v.key),
                trailing: Text(v.value,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: churchRed)),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                for (final line in widget.data.versesFooter)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(line,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontStyle: FontStyle.italic)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
