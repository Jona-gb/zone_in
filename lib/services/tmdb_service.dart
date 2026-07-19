import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/movie.dart';
import '../models/tv_models.dart';
import '../models/cast.dart';

class TMDBService {
  static const String _baseUrl = 'https://api.themoviedb.org/3';
  final String? _apiKey = dotenv.env['TMDB_API_KEY'];

  Future<List<Movie>> fetchTrendingMovies() async {
    return _fetchMovies('$_baseUrl/trending/movie/day');
  }

  Future<List<Movie>> fetchTrendingTVSeries() async {
    return _fetchMovies('$_baseUrl/trending/tv/day');
  }

  Future<List<Movie>> fetchPopularMovies() async {
    return _fetchMovies('$_baseUrl/movie/popular');
  }

  Future<List<Movie>> fetchTopRatedMovies() async {
    return _fetchMovies('$_baseUrl/movie/top_rated');
  }

  Future<List<Movie>> searchMovies(String query) async {
    return _fetchMovies('$_baseUrl/search/multi', extraParams: '&query=${Uri.encodeComponent(query)}');
  }

  Future<List<Genre>> fetchGenres({bool isTv = false}) async {
    final type = isTv ? 'tv' : 'movie';
    final response = await http.get(Uri.parse('$_baseUrl/genre/$type/list?api_key=$_apiKey'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> genres = data['genres'];
      return genres.map((json) => Genre.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load genres');
    }
  }

  Future<List<Cast>> fetchCredits(int id, {bool isTv = false}) async {
    final type = isTv ? 'tv' : 'movie';
    final response = await http.get(Uri.parse('$_baseUrl/$type/$id/credits?api_key=$_apiKey'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> cast = data['cast'];
      return cast.map((json) => Cast.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load credits');
    }
  }

  Future<List<Season>> fetchTVShowSeasons(int seriesId) async {
    final response = await http.get(Uri.parse('$_baseUrl/tv/$seriesId?api_key=$_apiKey'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> seasons = data['seasons'];
      return seasons.map((json) => Season.fromJson(json)).where((s) => s.seasonNumber > 0).toList();
    } else {
      throw Exception('Failed to load TV show seasons');
    }
  }

  Future<List<Episode>> fetchSeasonEpisodes(int seriesId, int seasonNumber) async {
    final response = await http.get(Uri.parse('$_baseUrl/tv/$seriesId/season/$seasonNumber?api_key=$_apiKey'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> episodes = data['episodes'];
      return episodes.map((json) => Episode.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load season episodes');
    }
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

  Future<String?> fetchVideoKey(int id, {bool isTv = false}) async {
    final type = isTv ? 'tv' : 'movie';
    final response = await http.get(
      Uri.parse('$_baseUrl/$type/$id/videos?api_key=$_apiKey'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> results = data['results'];
      final trailer = results.firstWhere(
        (v) => v['site'] == 'YouTube' && v['type'] == 'Trailer',
        orElse: () => results.isNotEmpty ? results[0] : null,
      );
      return trailer?['key'];
    }
    return null;
  }
}
