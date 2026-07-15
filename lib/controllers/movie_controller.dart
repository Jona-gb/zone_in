import 'package:get/get.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';
import '../services/stream_service.dart';

enum StreamType { youtube, archive, embed }

class StreamInfo {
  final String url;
  final StreamType type;
  StreamInfo(this.url, this.type);
}

class MovieController extends GetxController {
  final TMDBService _service = TMDBService();
  final StreamService _streamService = StreamService();

  var trendingMovies = <Movie>[].obs;
  var popularMovies = <Movie>[].obs;
  var topRatedMovies = <Movie>[].obs;
  var searchResults = <Movie>[].obs;
  var isLoading = true.obs;
  var isSearchLoading = false.obs;
  var currentNavIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllMovies();
  }

  void changeNavIndex(int index) {
    currentNavIndex.value = index;
  }

  Future<void> fetchAllMovies() async {
    try {
      isLoading(true);
      final trending = await _service.fetchTrendingMovies();
      final popular = await _service.fetchPopularMovies();
      final topRated = await _service.fetchTopRatedMovies();

      trendingMovies.assignAll(trending);
      popularMovies.assignAll(popular);
      topRatedMovies.assignAll(topRated);
    } catch (e) {
      Get.snackbar('Error', 'Could not fetch movies: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> searchMovies(String query) async {
    if (query.isEmpty) {
      searchResults.clear();
      return;
    }
    try {
      isSearchLoading(true);
      final results = await _service.searchMovies(query);
      searchResults.assignAll(results);
    } catch (e) {
      print("Search error: $e");
    } finally {
      isSearchLoading(false);
    }
  }

  Future<String?> getMovieTrailer(int id) async {
    return await _service.fetchVideoKey(id);
  }

  Future<StreamInfo?> getBestStream(Movie movie) async {
    // 1. Try Archive.org first (Legal & Clean)
    final fullMovieUrl = await _streamService.findFullMovieUrl(movie);
    if (fullMovieUrl != null) {
      return StreamInfo(fullMovieUrl, StreamType.archive);
    }

    // 2. Try Embed API (vidsrc.to)
    // Note: We provide this as an option, but also prepare the trailer as fallback
    final embedUrl = 'https://vidsrc.to/embed/movie/${movie.id}';
    
    // We also check for trailer key just in case the user wants to switch or if embed fails
    final youtubeKey = await _service.fetchVideoKey(movie.id);
    
    return StreamInfo(embedUrl, StreamType.embed);
  }
}
