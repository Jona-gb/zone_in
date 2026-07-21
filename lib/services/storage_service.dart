import 'package:get_storage/get_storage.dart';
import '../models/movie.dart';

class StorageService {
  final _box = GetStorage();
  
  static const String _watchlistKey = 'watchlist';
  static const String _historyKey = 'history';
  static const String _userNameKey = 'user_name';
  static const String _avatarIndexKey = 'avatar_index';

  // --- User Profile ---

  String getUserName() => _box.read(_userNameKey) ?? 'Movie Lover';
  void saveUserName(String name) => _box.write(_userNameKey, name);

  int getAvatarIndex() => _box.read(_avatarIndexKey) ?? 0;
  void saveAvatarIndex(int index) => _box.write(_avatarIndexKey, index);

  // --- Watchlist ---

  List<Movie> getWatchlist() {
    final List<dynamic>? storedData = _box.read(_watchlistKey);
    if (storedData == null) return [];
    return storedData.map((json) => Movie.fromJson(json)).toList();
  }

  void saveToWatchlist(List<Movie> movies) {
    _box.write(_watchlistKey, movies.map((m) => m.toJson()).toList());
  }

  // --- History ---

  List<Movie> getHistory() {
    final List<dynamic>? storedData = _box.read(_historyKey);
    if (storedData == null) return [];
    return storedData.map((json) => Movie.fromJson(json)).toList();
  }

  void saveHistory(List<Movie> movies) {
    _box.write(_historyKey, movies.map((m) => m.toJson()).toList());
  }

  // --- Utility ---

  void clearAll() {
    _box.erase();
  }
}
