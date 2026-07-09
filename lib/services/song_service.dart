import 'package:on_audio_query/on_audio_query.dart';

class SongService {
  static final OnAudioQuery audioQuery =
      OnAudioQuery();

  static Future<List<SongModel>> getSongs() async {
    return await audioQuery.querySongs(
      sortType: SongSortType.TITLE,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );
  }
}