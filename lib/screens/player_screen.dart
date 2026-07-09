import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:just_audio/just_audio.dart';
import '../services/audio_service.dart';
import '../services/favorite_service.dart';
import 'dart:async';
import 'dart:math';

enum RepeatMode { off, all, one }

class PlayerScreen extends StatefulWidget {
  final List<SongModel> songs;
  final int currentIndex;

  const PlayerScreen({
    super.key,
    required this.songs,
    required this.currentIndex,
  });

  @override
  State<PlayerScreen> createState() =>
      _PlayerScreenState();
}

class _PlayerScreenState
    extends State<PlayerScreen> {
  late int currentIndex;
   
   bool isShuffle = false;

    RepeatMode repeatMode =
    RepeatMode.off;

  bool isPlaying = true;
  bool isFavorite = false;
  Duration currentPosition = Duration.zero;
  String formatTime(Duration duration) {
  String twoDigits(int n) =>
      n.toString().padLeft(2, '0');

  final minutes =
      twoDigits(duration.inMinutes);

  final seconds =
      twoDigits(duration.inSeconds % 60);

  return '$minutes:$seconds';
}

  Duration totalDuration = Duration.zero;

  SongModel get currentSong =>
      widget.songs[currentIndex];

  @override
  void initState() {
    super.initState();

    currentIndex = widget.currentIndex;

    playCurrentSong();
    loadFavoriteStatus();
    
    // Listen to position changes
    AudioService.player.positionStream.listen((position) {
      setState(() {
        currentPosition = position;
      });
    });

    // Listen to duration changes
    AudioService.player.durationStream.listen((duration) {
      if (duration != null) {
        setState(() {
          totalDuration = duration;
        });
      }
    });

    // Listen for song completion
    AudioService.player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        handleSongEnd();
      }
    });
  }

  Future<void> playCurrentSong() async {
    await AudioService.playSong(
      currentSong.data,
      title: currentSong.title,
      artist: currentSong.artist ??
          'Unknown Artist',
    );

    setState(() {
      isPlaying = true;
    });
  }

  Future<void> togglePlay() async {
    if (isPlaying) {
      await AudioService.pauseSong();
    } else {
      await AudioService.playSong(
        currentSong.data,
        title: currentSong.title,
        artist: currentSong.artist ??
            'Unknown Artist',
      );
    }

    setState(() {
      isPlaying = !isPlaying;
    });
  }

  Future<void> nextSong() async {
    if (currentIndex <
        widget.songs.length - 1) {
      currentIndex++;

      await playCurrentSong();

      setState(() {});
    }
  }

  Future<void> previousSong() async {
    if (currentIndex > 0) {
      currentIndex--;

      await playCurrentSong();

      setState(() {});
    }
  }

  Future<void> handleSongEnd() async {
    if (repeatMode == RepeatMode.one) {
      await playCurrentSong();
      return;
    }

    if (isShuffle) {
      final random = Random();
      currentIndex = random.nextInt(widget.songs.length);
      await playCurrentSong();
      setState(() {});
      return;
    }

    if (currentIndex < widget.songs.length - 1) {
      currentIndex++;
      await playCurrentSong();
      setState(() {});
    } else {
      if (repeatMode == RepeatMode.all) {
        currentIndex = 0;
        await playCurrentSong();
        setState(() {});
      }
    }
  }

  void toggleShuffle() {
    setState(() {
      isShuffle = !isShuffle;
    });
  }

  void changeRepeatMode() {
    setState(() {
      if (repeatMode == RepeatMode.off) {
        repeatMode = RepeatMode.all;
      } else if (repeatMode == RepeatMode.all) {
        repeatMode = RepeatMode.one;
      } else {
        repeatMode = RepeatMode.off;
      }
    });
  }

  Future<void>
      loadFavoriteStatus() async {
    bool favorite =
        await FavoriteService.isFavorite(
      currentSong.id.toString(),
    );

    setState(() {
      isFavorite = favorite;
    });
  }

  Future<void> toggleFavorite() async {
    await FavoriteService.toggleFavorite(
      currentSong.id.toString(),
    );

    bool favorite =
        await FavoriteService.isFavorite(
      currentSong.id.toString(),
    );

    setState(() {
      isFavorite = favorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Now Playing'),
        actions: [
          IconButton(
            onPressed: toggleFavorite,
            icon: Icon(
              isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: Colors.red,
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E1E2C),
              Color(0xFF121212),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 20,
                    spreadRadius: 2,
                    color: Colors.black
                        .withOpacity(0.3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(30),
                child: QueryArtworkWidget(
                  id: currentSong.id,
                  type: ArtworkType.AUDIO,
                  nullArtworkWidget: Container(
                    color: Colors.grey.shade800,
                    child: const Icon(
                      Icons.music_note,
                      size: 120,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            Text(
              currentSong.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              currentSong.artist ??
                  'Unknown Artist',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade400,
              ),
            ),

            const SizedBox(height: 12),

            Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,
                children: [
                  Text(
                    formatTime(currentPosition),
                    style: const TextStyle(
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    formatTime(totalDuration),
                    style: const TextStyle(
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            Slider(
              activeColor: Colors.green,
              inactiveColor:
                  Colors.grey.shade700,
              min: 0,
              max: totalDuration.inSeconds
                  .toDouble(),
              value: currentPosition.inSeconds
                  .toDouble()
                  .clamp(
                    0,
                    totalDuration.inSeconds
                        .toDouble(),
                  ),
              onChanged: (value) async {
                await AudioService.seekSong(
                  Duration(
                    seconds: value.toInt(),
                  ),
                );
              },
            ),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                IconButton(
                  iconSize: 40,
                  onPressed: previousSong,
                  icon: const Icon(
                    Icons.skip_previous,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 15),
                IconButton(
                  iconSize: 60,
                  onPressed: togglePlay,
                  icon: Icon(
                    isPlaying
                        ? Icons.pause_circle
                        : Icons.play_circle,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 15),
                IconButton(
                  iconSize: 40,
                  onPressed: nextSong,
                  icon: const Icon(
                    Icons.skip_next,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                IconButton(
                  iconSize: 30,
                  onPressed: toggleShuffle,
                  icon: Icon(
                    Icons.shuffle,
                    color: isShuffle
                        ? Colors.green
                        : null,
                  ),
                ),
                const SizedBox(width: 30),
                IconButton(
                  iconSize: 30,
                  onPressed: changeRepeatMode,
                  icon: Icon(
                    repeatMode == RepeatMode.one
                        ? Icons.repeat_one
                        : Icons.repeat,
                    color:
                        repeatMode != RepeatMode.off
                            ? Colors.green
                            : null,
                  ),
                ),
              ],
            ),
            ],
          ),
        ),
      ),
    );
  }
}