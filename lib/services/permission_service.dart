import 'package:on_audio_query/on_audio_query.dart';

class PermissionService {
  static final OnAudioQuery audioQuery =
      OnAudioQuery();

  static Future<bool> checkPermission() async {
    try {
      return await audioQuery.permissionsStatus();
    } catch (e) {
      print('Error checking permission: $e');
      return false;
    }
  }

  static Future<bool> requestAudioPermission() async {
    try {
      final hasPermission =
          await audioQuery.permissionsStatus();

      if (hasPermission) {
        return true;
      }

      try {
        return await audioQuery.permissionsRequest();
      } catch (e) {
        if (e.toString().contains('Reply already submitted')) {
          // Permission dialog was already handled
          // Check permission status again
          await Future.delayed(const Duration(milliseconds: 500));
          return await audioQuery.permissionsStatus();
        }
        rethrow;
      }
    } catch (e) {
      print('Error requesting permission: $e');
      return false;
    }
  }
}