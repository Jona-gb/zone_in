import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/movie.dart';
import '../models/tv_models.dart';
import '../models/cast.dart';
import '../services/tmdb_service.dart';
import '../services/stream_service.dart';
import '../services/storage_service.dart';

enum StreamType { youtube, archive, embed }

class StreamInfo {
  final String url;
  final StreamType type;
  final List<String>? alternativeServers;
  StreamInfo(this.url, this.type, {this.alternativeServers});
}

class MovieController extends GetxController {
  final TMDBService _service = TMDBService();
  final StreamService _streamService = StreamService();
  final StorageService _storage = StorageService();

  final List<String> embedServers = [
    'https://vidsrc.to/embed/movie/',
    'https://vidsrc.me/embed/movie/',
    'https://2embed.cc/embed/movie/',
  ];

  final List<String> tvEmbedServers = [
    'https://vidsrc.to/embed/tv/',
    'https://vidsrc.me/embed/tv/',
    'https://2embed.cc/embed/tv/',
  ];

  var trendingMovies = <Movie>[].obs;
  var popularMovies = <Movie>[].obs;
  var topRatedMovies = <Movie>[].obs;
  var trendingTVSeries = <Movie>[].obs;
  var searchResults = <Movie>[].obs;

  var isLoading = true.obs;
  var isSearchLoading = false.obs;
  var currentNavIndex = 0.obs;

  // Search Specific State
  var searchType = "All".obs;
  var searchQuery = "".obs;

  // TV Specific State
  var seasons = <Season>[].obs;
  var episodes = <Episode>[].obs;
  var isTVDetailsLoading = false.obs;
  var selectedSeasonNumber = 1.obs;
  var hasError = false.obs;

  // Personalization State
  var watchlist = <Movie>[].obs;
  var history = <Movie>[].obs;
  var selectedCategory = "All".obs;
  var userName = "Movie Lover".obs;
  var avatarIndex = 0.obs;

  // Extra Details State
  var castList = <Cast>[].obs;
  var movieGenres = <Genre>[].obs;
  var tvGenres = <Genre>[].obs;
  var selectedGenreId = 0.obs;

  @override
  void onInit() {
    super.onInit();
    watchlist.assignAll(_storage.getWatchlist());
    history.assignAll(_storage.getHistory());
    userName.value = _storage.getUserName();
    avatarIndex.value = _storage.getAvatarIndex();
    fetchAllMovies();
    fetchInitialGenres();
  }

  void updateProfile(String name, int index) {
    userName.value = name;
    avatarIndex.value = index;
    _storage.saveUserName(name);
    _storage.saveAvatarIndex(index);
  }

  void resetApp() {
    _storage.clearAll();
    watchlist.clear();
    history.clear();
    userName.value = "Movie Lover";
    avatarIndex.value = 0;
    Get.snackbar("Reset", "App data has been cleared.");
  }

  Future<void> fetchInitialGenres() async {
    try {
      final mGenres = await _service.fetchGenres(isTv: false);
      final tGenres = await _service.fetchGenres(isTv: true);
      movieGenres.assignAll(mGenres);
      tvGenres.assignAll(tGenres);
    } catch (e) {
      debugPrint("Genres fetch error: $e");
    }
  }

  void setGenre(int id) {
    if (selectedGenreId.value == id) {
      selectedGenreId.value = 0;
    } else {
      selectedGenreId.value = id;
    }
  }

  List<Genre> get currentDisplayGenres {
    if (selectedCategory.value == "TV Show") return tvGenres;
    return movieGenres;
  }

  void changeNavIndex(int index) {
    currentNavIndex.value = index;
  }

  void setSearchType(String type) {
    searchType.value = type;
    if (searchQuery.value.isNotEmpty) {
      searchMovies(searchQuery.value);
    }
  }

  void clearSearch() {
    searchQuery.value = "";
    searchResults.clear();
  }

  void setCategory(String category) {
    selectedCategory.value = category;
  }

  // --- Filtering Logic ---
  List<Movie> get filteredTrendingMovies {
    List<Movie> list = trendingMovies;
    if (selectedCategory.value == "Movies") list = list.where((m) => !m.isTv).toList();
    if (selectedCategory.value == "TV Show") list = list.where((m) => m.isTv).toList();
    
    if (selectedGenreId.value != 0) {
      list = list.where((m) => m.genreIds.contains(selectedGenreId.value)).toList();
    }
    return list;
  }

  List<Movie> get filteredPopularMovies {
    List<Movie> list = popularMovies;
    if (selectedCategory.value == "Movies") list = list.where((m) => !m.isTv).toList();
    if (selectedCategory.value == "TV Show") list = list.where((m) => m.isTv).toList();
    
    if (selectedGenreId.value != 0) {
      list = list.where((m) => m.genreIds.contains(selectedGenreId.value)).toList();
    }
    return list;
  }

  // --- Persistence Logic ---

  void toggleWatchlist(Movie movie) {
    if (isFavorite(movie.id)) {
      watchlist.removeWhere((m) => m.id == movie.id);
    } else {
      watchlist.add(movie);
    }
    _storage.saveToWatchlist(watchlist);
  }

  bool isFavorite(int id) {
    return watchlist.any((m) => m.id == id);
  }

  void addToHistory(Movie movie) {
    history.removeWhere((m) => m.id == movie.id);
    history.insert(0, movie);
    if (history.length > 20) history.removeLast();
    _storage.saveHistory(history);
  }

  Future<void> fetchAllMovies() async {
    isLoading(true);
    hasError(false);

    // Fetch each category independently so one failure doesn't block everything
    try {
      final futures = [
        _service.fetchTrendingMovies().then((val) => trendingMovies.assignAll(val)).catchError((e) => debugPrint("Trending Movies error: $e")),
        _service.fetchPopularMovies().then((val) => popularMovies.assignAll(val)).catchError((e) => debugPrint("Popular Movies error: $e")),
        _service.fetchTopRatedMovies().then((val) => topRatedMovies.assignAll(val)).catchError((e) => debugPrint("Top Rated error: $e")),
        _service.fetchTrendingTVSeries().then((val) => trendingTVSeries.assignAll(val)).catchError((e) => debugPrint("Trending TV error: $e")),
      ];

      await Future.wait(futures);
      
      if (trendingMovies.isEmpty && popularMovies.isEmpty && topRatedMovies.isEmpty && trendingTVSeries.isEmpty) {
        hasError(true);
      }
    } catch (e) {
      hasError(true);
      debugPrint("General fetch error: $e");
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchTVDetails(int seriesId) async {
    castList.clear(); // Clear previous cast
    try {
      isTVDetailsLoading(true);
      final fetchedSeasons = await _service.fetchTVShowSeasons(seriesId);
      seasons.assignAll(fetchedSeasons);

      // Fetch Cast too
      final fetchedCast = await _service.fetchCredits(seriesId, isTv: true);
      castList.assignAll(fetchedCast);

      if (seasons.isNotEmpty) {
        await fetchSeasonEpisodes(seriesId, seasons[0].seasonNumber);
      }
    } catch (e) {
      print("TV Details error: $e");
    } finally {
      isTVDetailsLoading(false);
    }
  }

  Future<void> fetchMovieDetails(int movieId) async {
    castList.clear();
    try {
      final fetchedCast = await _service.fetchCredits(movieId, isTv: false);
      castList.assignAll(fetchedCast);
    } catch (e) {
      print("Movie details error: $e");
    }
  }

  Future<void> fetchSeasonEpisodes(int seriesId, int seasonNumber) async {
    try {
      selectedSeasonNumber.value = seasonNumber;
      final fetchedEpisodes = await _service.fetchSeasonEpisodes(seriesId, seasonNumber);
      episodes.assignAll(fetchedEpisodes);
    } catch (e) {
      print("Season episodes error: $e");
    }
  }

  Future<void> searchMovies(String query) async {
    searchQuery.value = query;
    if (query.isEmpty) {
      searchResults.clear();
      return;
    }
    try {
      isSearchLoading(true);
      // Multi-search for TMDB supports movie, tv, person
      List<Movie> results = await _service.searchMovies(query);
      
      // Filter locally based on searchType if needed
      if (searchType.value == "Movies") {
        results = results.where((m) => !m.isTv).toList();
      } else if (searchType.value == "TV Show") {
        results = results.where((m) => m.isTv).toList();
      }
      
      searchResults.assignAll(results);
    } catch (e) {
      print("Search error: $e");
    } finally {
      isSearchLoading(false);
    }
  }

  Future<StreamInfo?> getBestStream(Movie movie, {int? season, int? episode}) async {
    if (movie.isTv && season != null && episode != null) {
      final List<String> servers = tvEmbedServers.map((s) => "$s${movie.id}/$season/$episode").toList();
      return StreamInfo(servers[0], StreamType.embed, alternativeServers: servers);
    }

    // Default Movie Logic
    final fullMovieUrl = await _streamService.findFullMovieUrl(movie);
    if (fullMovieUrl != null) {
      return StreamInfo(fullMovieUrl, StreamType.archive);
    }

    final List<String> servers = embedServers.map((s) => "$s${movie.id}").toList();
    return StreamInfo(servers[0], StreamType.embed, alternativeServers: servers);
  }

  Future<String?> getMovieTrailer(int id, bool isTv) async {
    return await _service.fetchVideoKey(id, isTv: isTv);
  }
}
