import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../services/song_service.dart';
import '../services/permission_service.dart';
import 'player_screen.dart';

class SongListScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkMode;

  const SongListScreen({
    super.key,
    required this.toggleTheme,
    required this.isDarkMode,
  });

  @override
  State<SongListScreen> createState() =>
      _SongListScreenState();
}

class _SongListScreenState
    extends State<SongListScreen> {
  List<SongModel> songs = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    requestPermissionAndLoadSongs();
  }

  Future<void> requestPermissionAndLoadSongs() async {
    try {
      final granted = await PermissionService.requestAudioPermission();
      
      if (granted) {
        await loadSongs();
      } else {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permission denied to access audio files'),
          ),
        );
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    }
  }

  Future<void> loadSongs() async {
    songs = await SongService.getSongs();

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Songs'),
        actions: [
          IconButton(
            onPressed: widget.toggleTheme,
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : songs.isEmpty
              ? const Center(
                  child: Text(
                    'No songs found on device',
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : ListView.builder(
              itemCount: songs.length,
              itemBuilder: (context, index) {
                final song = songs[index];

                return ListTile(
                  leading: const Icon(
                    Icons.music_note,
                  ),

                  title: Text(song.title),

                  subtitle: Text(
                    song.artist ??
                        'Unknown Artist',
                  ),

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlayerScreen(
                          songs: songs,
                          currentIndex: index,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}