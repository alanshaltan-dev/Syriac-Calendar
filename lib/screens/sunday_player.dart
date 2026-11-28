import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../data.dart';
import '../theme.dart';
import 'playlist_page.dart';

const _params = YoutubePlayerParams(
  // YouTube refuses embeds whose page claims to be youtube.com (error 152),
  // which is this package's 5.x default. Identify as the privacy-enhanced host.
  origin: 'https://www.youtube-nocookie.com',
  showControls: true,
  showFullscreenButton: false, // we use our own full-screen page
  strictRelatedVideos: true,
  playsInline: true,
);

/// The Sunday playlist, playing right on the Sunday's page.
class SundayPlayer extends StatefulWidget {
  final DayInfo day;
  const SundayPlayer({super.key, required this.day});

  @override
  State<SundayPlayer> createState() => SundayPlayerState();
}

class SundayPlayerState extends State<SundayPlayer> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(params: _params);
    _controller.cuePlaylist(
      list: [widget.day.playlist!],
      listType: ListType.playlist,
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  /// Starts playback (used by the "Watch this Sunday's playlist" button).
  void play() => _controller.playVideo();

  Future<void> _fullScreen() async {
    int index = 0;
    double seconds = 0;
    try {
      index = await _controller.playlistIndex;
      seconds = await _controller.currentTime;
    } catch (_) {}
    await _controller.pauseVideo();
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _FullScreenPlayer(
          playlist: widget.day.playlist!, index: index, seconds: seconds),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          YoutubePlayer(controller: _controller, aspectRatio: 16 / 9),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Previous video',
                  icon: const Icon(Icons.skip_previous_rounded),
                  onPressed: () => _controller.previousVideo(),
                ),
                IconButton(
                  tooltip: 'Next video',
                  icon: const Icon(Icons.skip_next_rounded),
                  onPressed: () => _controller.nextVideo(),
                ),
                IconButton(
                  tooltip: 'Full screen',
                  icon: const Icon(Icons.fullscreen_rounded),
                  onPressed: _fullScreen,
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    _controller.pauseVideo();
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => PlaylistPage(day: widget.day)));
                  },
                  child: const Text('Open the full playlist',
                      style: TextStyle(color: churchRed)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Landscape, full-screen playback that picks up where the page left off.
class _FullScreenPlayer extends StatefulWidget {
  final String playlist;
  final int index;
  final double seconds;
  const _FullScreenPlayer(
      {required this.playlist, required this.index, required this.seconds});

  @override
  State<_FullScreenPlayer> createState() => _FullScreenPlayerState();
}

class _FullScreenPlayerState extends State<_FullScreenPlayer> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _controller = YoutubePlayerController(params: _params);
    _controller.loadPlaylist(
      list: [widget.playlist],
      listType: ListType.playlist,
      index: widget.index,
      startSeconds: widget.seconds,
    );
  }

  @override
  void dispose() {
    _controller.close();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(child: YoutubePlayer(controller: _controller, aspectRatio: 16 / 9)),
          SafeArea(
            child: IconButton(
              tooltip: 'Exit full screen',
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
