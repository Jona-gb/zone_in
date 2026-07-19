class Movie {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final double voteAverage;
  final String releaseDate;
  final bool isTv;
  final List<int> genreIds;

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.voteAverage,
    required this.releaseDate,
    this.isTv = false,
    this.genreIds = const [],
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    // TMDB uses 'name' and 'first_air_date' for TV shows
    // But when reading from local storage, we trust our own 'isTv' flag
    final bool isTv = json['isTv'] ?? (json['first_air_date'] != null || json['name'] != null);
    
    return Movie(
      id: json['id'],
      title: json['title'] ?? json['name'] ?? 'No Title',
      overview: json['overview'] ?? '',
      posterPath: json['poster_path'] ?? json['posterPath'] ?? '',
      backdropPath: json['backdrop_path'] ?? json['backdropPath'] ?? '',
      voteAverage: (json['vote_average'] ?? json['voteAverage'] as num).toDouble(),
      releaseDate: json['release_date'] ?? json['releaseDate'] ?? json['first_air_date'] ?? '',
      isTv: isTv,
      genreIds: List<int>.from(json['genre_ids'] ?? json['genreIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'overview': overview,
    'posterPath': posterPath,
    'backdropPath': backdropPath,
    'voteAverage': voteAverage,
    'releaseDate': releaseDate,
    'isTv': isTv,
    'genreIds': genreIds,
  };

  String get fullPosterPath => 'https://image.tmdb.org/t/p/w500$posterPath';
  String get fullBackdropPath => 'https://image.tmdb.org/t/p/w780$backdropPath';

  factory Movie.mock({bool isTv = false}) {
    return Movie(
      id: 0,
      title: isTv ? 'Loading TV Show' : 'Loading Movie Title',
      overview: 'This is a placeholder for the overview that will be loaded from the API.',
      posterPath: '',
      backdropPath: '',
      voteAverage: 0.0,
      releaseDate: '2024-01-01',
      isTv: isTv,
    );
  }
}
