import 'package:just_audio/just_audio.dart';

class AudioService {
  static final AudioPlayer player =
      AudioPlayer();

  static Future<void> playSong(
    String path, {
    required String title,
    required String artist,
  }) async {
    try {
      await player.setFilePath(path);
      await player.play();
    } catch (e) {
      print('Error playing song: $e');
    }
  }

  static Future<void> pauseSong() async {
    try {
      await player.pause();
    } catch (e) {
      print('Error pausing: $e');
    }
  }

  static Future<void> seekSong(
      Duration position) async {
    try {
      await player.seek(position);
    } catch (e) {
      print('Error seeking: $e');
    }
  }

  static Future<void> resumeSong() async {
    try {
      await player.play();
    } catch (e) {
      print('Error resuming: $e');
    }
  }
}