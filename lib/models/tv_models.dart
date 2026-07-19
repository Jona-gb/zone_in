class Season {
  final int id;
  final int seasonNumber;
  final String name;
  final String overview;
  final String posterPath;
  final int episodeCount;

  Season({
    required this.id,
    required this.seasonNumber,
    required this.name,
    required this.overview,
    required this.posterPath,
    required this.episodeCount,
  });

  factory Season.fromJson(Map<String, dynamic> json) {
    return Season(
      id: json['id'],
      seasonNumber: json['season_number'],
      name: json['name'] ?? 'Season ${json['season_number']}',
      overview: json['overview'] ?? '',
      posterPath: json['poster_path'] ?? '',
      episodeCount: json['episode_count'] ?? 0,
    );
  }
}

class Episode {
  final int id;
  final int episodeNumber;
  final String name;
  final String overview;
  final String stillPath;
  final double voteAverage;

  Episode({
    required this.id,
    required this.episodeNumber,
    required this.name,
    required this.overview,
    required this.stillPath,
    required this.voteAverage,
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      id: json['id'],
      episodeNumber: json['episode_number'],
      name: json['name'] ?? 'Episode ${json['episode_number']}',
      overview: json['overview'] ?? '',
      stillPath: json['still_path'] ?? '',
      voteAverage: (json['vote_average'] as num).toDouble(),
    );
  }
}
