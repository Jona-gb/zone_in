import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class StreamService {
  static const String _searchUrl = 'https://archive.org/advancedsearch.php';
  static const String _metadataUrl = 'https://archive.org/metadata';

  /// Searches for a full movie on Archive.org based on title and year.
  Future<String?> findFullMovieUrl(Movie movie) async {
    final year = movie.releaseDate.split('-')[0];
    final query = 'title:("${movie.title}") AND year:($year) AND mediatype:movies';
    
    try {
      final response = await http.get(Uri.parse(
        '$_searchUrl?q=$query&output=json&fields=identifier&rows=1'
      ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final docs = data['response']['docs'] as List;
        
        if (docs.isNotEmpty) {
          final identifier = docs[0]['identifier'];
          return await _getBestStreamUrl(identifier);
        }
      }
    } catch (e) {
      print('Archive.org search error: $e');
    }
    return null;
  }

  Future<String?> _getBestStreamUrl(String identifier) async {
    try {
      final response = await http.get(Uri.parse('$_metadataUrl/$identifier'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final files = data['files'] as List;

        // 1. Try to find HLS (best for mobile)
        final hlsFile = files.firstWhere(
          (f) => f['name'].toString().endsWith('.m3u8'),
          orElse: () => null,
        );
        if (hlsFile != null) {
          return 'https://archive.org/download/$identifier/${hlsFile['name']}';
        }

        // 2. Try to find MP4 (standard quality)
        final mp4File = files.firstWhere(
          (f) => f['name'].toString().endsWith('.mp4') && f['format'].toString().contains('MPEG4'),
          orElse: () => null,
        );
        if (mp4File != null) {
          return 'https://archive.org/download/$identifier/${mp4File['name']}';
        }
      }
    } catch (e) {
      print('Archive.org metadata error: $e');
    }
    return null;
  }
}
