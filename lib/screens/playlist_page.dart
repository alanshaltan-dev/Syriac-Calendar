import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../data.dart';
import '../theme.dart';
import 'day_view.dart';

/// Shows a Sunday's YouTube playlist inside the app.
class PlaylistPage extends StatefulWidget {
  final DayInfo day;
  const PlaylistPage({super.key, required this.day});

  @override
  State<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  late final WebViewController _controller;
  int _progress = 0;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) => setState(() => _progress = p),
      ))
      ..loadRequest(Uri.parse(widget.day.playlistUrl!));
  }

  Future<void> _openInYouTube() async {
    await launchUrl(Uri.parse(widget.day.playlistUrl!),
        mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.day;
    final title = d.events.isNotEmpty ? d.events.first : 'Sunday playlist';
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('${monthNames[d.date.month - 1]} ${d.date.day} Playlist',
                style: const TextStyle(fontSize: 17)),
            Text(title,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
                overflow: TextOverflow.ellipsis),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Open in YouTube',
            icon: const Icon(Icons.open_in_new),
            onPressed: _openInYouTube,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_progress < 100)
            LinearProgressIndicator(value: _progress / 100, color: churchRed),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    );
  }
}

/// The card on a Sunday's page that opens its playlist.
class PlaylistCard extends StatelessWidget {
  final CalendarData data;
  final DayInfo day;
  final String label;
  const PlaylistCard(
      {super.key,
      required this.data,
      required this.day,
      this.label = "Watch this Sunday's playlist"});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFFFEBEE),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 48,
          height: 34,
          decoration: BoxDecoration(
              color: const Color(0xFFFF0000), borderRadius: BorderRadius.circular(9)),
          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
        ),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(day.events.isNotEmpty ? day.events.first : 'Sunday playlist'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => DayPage(data: data, date: day.date))),
      ),
    );
  }
}
