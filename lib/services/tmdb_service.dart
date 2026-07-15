import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/movie.dart';

class TMDBService {
  static const String _baseUrl = 'https://api.themoviedb.org/3';
  final String? _apiKey = dotenv.env['TMDB_API_KEY'];

  Future<List<Movie>> fetchTrendingMovies() async {
    return _fetchMovies('$_baseUrl/trending/all/day');
  }

  Future<List<Movie>> fetchPopularMovies() async {
    return _fetchMovies('$_baseUrl/movie/popular');
  }

  Future<List<Movie>> fetchTopRatedMovies() async {
    return _fetchMovies('$_baseUrl/movie/top_rated');
  }

  Future<List<Movie>> searchMovies(String query) async {
    return _fetchMovies('$_baseUrl/search/movie', extraParams: '&query=${Uri.encodeComponent(query)}');
  }

  Future<List<Movie>> _fetchMovies(String url, {String extraParams = ''}) async {
    final response = await http.get(Uri.parse('$url?api_key=$_apiKey$extraParams'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> results = data['results'];
      return results.map((json) => Movie.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load movies');
    }
  }

  Future<String?> fetchVideoKey(int movieId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/movie/$movieId/videos?api_key=$_apiKey'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> results = data['results'];
      // Look for YouTube trailer
      final trailer = results.firstWhere(
        (v) => v['site'] == 'YouTube' && v['type'] == 'Trailer',
        orElse: () => results.isNotEmpty ? results[0] : null,
      );
      return trailer?['key'];
    }
    return null;
  }
}
