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
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE8B04C),
          surface: Color(0xFF171717),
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
  LoopMode _loopMode = LoopMode.off;

  Track get _track => tracks[_trackIndex];

  @override
  void initState() {
    super.initState();
    _loadTrack();
  }

  Future<void> _loadTrack() async {
    final track = _track;
    setState(() => _isLoading = true);
    await _player.setAsset(track.audio);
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
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF202020), Color(0xFF0B0B0B)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 820;
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        isWide ? 48 : 20,
                        isWide ? 24 : 16,
                        isWide ? 48 : 20,
                        isWide ? 32 : 20,
                      ),
                      child: Column(
                        children: [
                          const _TopBar(),
                          const SizedBox(height: 24),
                          Expanded(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 1180),
                                child: isWide
                                    ? Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            flex: 5,
                                            child: _Cover(track: _track),
                                          ),
                                          const SizedBox(width: 64),
                                          Expanded(
                                            flex: 6,
                                            child: _PlayerPanel(
                                              track: _track,
                                              trackIndex: _trackIndex,
                                              isLoading: _isLoading,
                                              loopMode: _loopMode,
                                              player: _player,
                                              onTrackChanged: _changeTrack,
                                              onLoopModeChanged: (mode) async {
                                                await _player.setLoopMode(mode);
                                                setState(() => _loopMode = mode);
                                              },
                                            ),
                                          ),
                                        ],
                                      )
                                    : Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              maxWidth: 420,
                                            ),
                                            child: _Cover(track: _track),
                                          ),
                                          const SizedBox(height: 28),
                                          _PlayerPanel(
                                            track: _track,
                                            trackIndex: _trackIndex,
                                            isLoading: _isLoading,
                                            loopMode: _loopMode,
                                            player: _player,
                                            onTrackChanged: _changeTrack,
                                            onLoopModeChanged: (mode) async {
                                              await _player.setLoopMode(mode);
                                              setState(() => _loopMode = mode);
                                            },
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFE8B04C),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.music_note_rounded,
            color: Color(0xFF171717),
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'RBG',
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const Spacer(),
        const Text(
          'MUSIC PLAYER',
          style: TextStyle(
            color: Color(0xFF9D9D9D),
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
      ],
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
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x8A000000),
                  blurRadius: 50,
                  offset: Offset(0, 24),
                ),
              ],
              image: DecorationImage(
                image: AssetImage(track.image),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: Colors.white.withOpacity(0.10),
              ),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0x26000000)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerPanel extends StatelessWidget {
  const _PlayerPanel({
    required this.track,
    required this.trackIndex,
    required this.isLoading,
    required this.loopMode,
    required this.player,
    required this.onTrackChanged,
    required this.onLoopModeChanged,
  });

  final Track track;
  final int trackIndex;
  final bool isLoading;
  final LoopMode loopMode;
  final AudioPlayer player;
  final Future<void> Function(int) onTrackChanged;
  final Future<void> Function(LoopMode) onLoopModeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NOW PLAYING',
                    style: GoogleFonts.manrope(
                      color: const Color(0xFFE8B04C),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    track.title,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 42,
                      height: 1.05,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    track.artist,
                    style: const TextStyle(
                      color: Color(0xFFBDBDBD),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${trackIndex + 1} / ${tracks.length}',
                style: const TextStyle(
                  color: Color(0xFFCFCFCF),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        StreamBuilder<Duration?>(
          stream: player.positionStream,
          builder: (context, positionSnapshot) {
            final position = positionSnapshot.data ?? Duration.zero;
            final duration = player.duration ?? Duration.zero;
            final max = duration.inMilliseconds.toDouble();
            final rawValue = position.inMilliseconds.toDouble();
            final value = max <= 0 ? 0.0 : rawValue.clamp(0.0, max);
            return Column(
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: const Color(0xFFE8B04C),
                    inactiveTrackColor: const Color(0xFF383838),
                    thumbColor: const Color(0xFFE8B04C),
                    overlayColor: const Color(0x22E8B04C),
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 7,
                    ),
                  ),
                  child: Slider(
                    value: value.toDouble(),
                    max: max <= 0 ? 1 : max,
                    onChanged: max <= 0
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
                    Text(
                      _format(position),
                      style: const TextStyle(
                        color: Color(0xFF9D9D9D),
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      _format(duration),
                      style: const TextStyle(
                        color: Color(0xFF9D9D9D),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _CircleControl(
              tooltip: loopMode == LoopMode.one
                  ? 'Repeat one'
                  : 'Repeat off',
              icon: loopMode == LoopMode.one
                  ? Icons.repeat_one_rounded
                  : Icons.repeat_rounded,
              selected: loopMode == LoopMode.one,
              onPressed: () {
                onLoopModeChanged(
                  loopMode == LoopMode.one ? LoopMode.off : LoopMode.one,
                );
              },
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Previous',
                  iconSize: 34,
                  onPressed: () {
                    onTrackChanged(
                      (trackIndex - 1 + tracks.length) % tracks.length,
                    );
                  },
                  icon: const Icon(Icons.skip_previous_rounded),
                ),
                const SizedBox(width: 12),
                StreamBuilder<PlayerState>(
                  stream: player.playerStateStream,
                  builder: (context, snapshot) {
                    final playing = snapshot.data?.playing ?? false;
                    return Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE8B04C),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x55E8B04C),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: isLoading
                          ? const Padding(
                              padding: EdgeInsets.all(23),
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: Color(0xFF171717),
                              ),
                            )
                          : IconButton(
                              tooltip: playing ? 'Pause' : 'Play',
                              iconSize: 38,
                              color: const Color(0xFF171717),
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
                const SizedBox(width: 12),
                IconButton(
                  tooltip: 'Next',
                  iconSize: 34,
                  onPressed: () {
                    onTrackChanged((trackIndex + 1) % tracks.length);
                  },
                  icon: const Icon(Icons.skip_next_rounded),
                ),
              ],
            ),
            _CircleControl(
              tooltip: 'Volume',
              icon: Icons.volume_up_rounded,
              onPressed: () {
                player.setVolume(player.volume > 0 ? 0 : 1);
              },
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          decoration: BoxDecoration(
            color: const Color(0xFF181818),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(tracks.length, (index) {
              final item = tracks[index];
              final selected = index == trackIndex;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onTrackChanged(index),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0x26E8B04C)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: Image.asset(
                            item.image,
                            width: 52,
                            height: 52,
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
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.artist,
                                style: const TextStyle(
                                  color: Color(0xFF9D9D9D),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (selected)
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Icon(
                              Icons.graphic_eq_rounded,
                              color: Color(0xFFE8B04C),
                              size: 22,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  String _format(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _CircleControl extends StatelessWidget {
  const _CircleControl({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.selected = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: selected
            ? const Color(0x33E8B04C)
            : Colors.white.withOpacity(0.06),
        foregroundColor: selected
            ? const Color(0xFFE8B04C)
            : const Color(0xFFBDBDBD),
        minimumSize: const Size(44, 44),
      ),
      icon: Icon(icon, size: 20),
    );
  }
}
