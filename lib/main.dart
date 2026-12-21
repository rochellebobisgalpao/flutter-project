import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

void main() {
  runApp(const RbgApp());
}

class Track {
  const Track({
    required this.title,
    required this.artist,
    required this.image,
    required this.audio,
  });

  final String title;
  final String artist;
  final String image;
  final String audio;
}

const tracks = [
  Track(
    title: 'Stay With Me Goblin',
    artist: 'RBG',
    image: 'assets/StayWithMeGoblin.jpg',
    audio: 'assets/audio/StayWithMeGoblin.mp3',
  ),
  Track(
    title: 'Aphrodite',
    artist: 'RBG',
    image: 'assets/aphroditeImage.jpg',
    audio: 'assets/audio/Aphrodite.mp3',
  ),
];

class RbgApp extends StatelessWidget {
  const RbgApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RBG Music',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101010),
        textTheme: GoogleFonts.manropeTextTheme(
          ThemeData.dark().textTheme,
        ),
      ),
      home: const MusicPlayer(),
    );
  }
}

class MusicPlayer extends StatefulWidget {
  const MusicPlayer({super.key});

  @override
  State<MusicPlayer> createState() => _MusicPlayerState();
}

class _MusicPlayerState extends State<MusicPlayer> {
  final AudioPlayer _player = AudioPlayer();
  int _trackIndex = 0;
  bool _isLoading = false;

  Track get _track => tracks[_trackIndex];

  @override
  void initState() {
    super.initState();
    _loadTrack();
  }

  Future<void> _loadTrack() async {
    setState(() => _isLoading = true);
    await _player.setAsset(_track.audio);
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _changeTrack(int index) async {
    if (index == _trackIndex) {
      return;
    }
    await _player.stop();
    setState(() => _trackIndex = index);
    await _loadTrack();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 760;
                final content = isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 5, child: _Cover(track: _track)),
                          const SizedBox(width: 56),
                          Expanded(
                            flex: 6,
                            child: _PlayerPanel(
                              track: _track,
                              trackIndex: _trackIndex,
                              isLoading: _isLoading,
                              player: _player,
                              onTrackChanged: _changeTrack,
                            ),
                          ),
                        ],
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            _Cover(track: _track),
                            const SizedBox(height: 32),
                            _PlayerPanel(
                              track: _track,
                              trackIndex: _trackIndex,
                              isLoading: _isLoading,
                              player: _player,
                              onTrackChanged: _changeTrack,
                            ),
                          ],
                        ),
                      );
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 40 : 0,
                    vertical: isWide ? 40 : 0,
                  ),
                  child: content,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 40,
              offset: Offset(0, 20),
            ),
          ],
          image: DecorationImage(
            image: AssetImage(track.image),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class _PlayerPanel extends StatelessWidget {
  const _PlayerPanel({
    required this.track,
    required this.trackIndex,
    required this.isLoading,
    required this.player,
    required this.onTrackChanged,
  });

  final Track track;
  final int trackIndex;
  final bool isLoading;
  final AudioPlayer player;
  final Future<void> Function(int) onTrackChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'NOW PLAYING',
          style: GoogleFonts.manrope(
            color: const Color(0xFFE6A84A),
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.4,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          track.title,
          style: GoogleFonts.playfairDisplay(
            fontSize: 44,
            height: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          track.artist,
          style: const TextStyle(
            color: Color(0xFFBDBDBD),
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 36),
        StreamBuilder<Duration?>(
          stream: player.positionStream,
          builder: (context, positionSnapshot) {
            final position = positionSnapshot.data ?? Duration.zero;
            final duration = player.duration ?? Duration.zero;
            final max = duration.inMilliseconds.toDouble();
            final value = max == 0
                ? 0
                : (position.inMilliseconds.toDouble()).clamp(0, max);
            return Column(
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: const Color(0xFFE6A84A),
                    inactiveTrackColor: const Color(0xFF3A3A3A),
                    thumbColor: const Color(0xFFE6A84A),
                    overlayColor: const Color(0x22E6A84A),
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 7,
                    ),
                  ),
                  child: Slider(
                    value: value.toDouble(),
                    max: max == 0 ? 1 : max,
                    onChanged: max == 0
                        ? null
                        : (milliseconds) {
                            player.seek(
                              Duration(milliseconds: milliseconds.toInt()),
                            );
                          },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_format(position)),
                    Text(_format(duration)),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Previous',
              iconSize: 32,
              onPressed: () {
                onTrackChanged((trackIndex - 1 + tracks.length) % tracks.length);
              },
              icon: const Icon(Icons.skip_previous_rounded),
            ),
            const SizedBox(width: 20),
            StreamBuilder<PlayerState>(
              stream: player.playerStateStream,
              builder: (context, snapshot) {
                final playing = snapshot.data?.playing ?? false;
                return Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE6A84A),
                    shape: BoxShape.circle,
                  ),
                  child: isLoading
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: Color(0xFF101010),
                          ),
                        )
                      : IconButton(
                          tooltip: playing ? 'Pause' : 'Play',
                          iconSize: 38,
                          color: const Color(0xFF101010),
                          onPressed: () {
                            if (playing) {
                              player.pause();
                            } else {
                              player.play();
                            }
                          },
                          icon: Icon(
                            playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                        ),
                );
              },
            ),
            const SizedBox(width: 20),
            IconButton(
              tooltip: 'Next',
              iconSize: 32,
              onPressed: () {
                onTrackChanged((trackIndex + 1) % tracks.length);
              },
              icon: const Icon(Icons.skip_next_rounded),
            ),
          ],
        ),
        const SizedBox(height: 28),
        ...List.generate(tracks.length, (index) {
          final item = tracks[index];
          final selected = index == trackIndex;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onTrackChanged(index),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFF242424) : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        item.image,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          Text(
                            item.artist,
                            style: const TextStyle(
                              color: Color(0xFF9D9D9D),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      const Icon(
                        Icons.graphic_eq_rounded,
                        color: Color(0xFFE6A84A),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  String _format(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
