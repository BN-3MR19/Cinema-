class Movie {
  final int id;
  final String title;
  final String? description;
  final int durationMin;
  final String? posterUrl;
  final String? genre;
  final String? releaseDate;

  Movie({
    required this.id,
    required this.title,
    this.description,
    required this.durationMin,
    this.posterUrl,
    this.genre,
    this.releaseDate,
  });

  factory Movie.fromJson(Map<String, dynamic> json) => Movie(
    id: json['id'] as int? ?? 0,
    title: json['title'] as String? ?? '',
    description: json['description'] as String?,
    durationMin: int.tryParse(json['duration_min']?.toString() ?? '') ?? 90,
    posterUrl: json['poster_url'] as String?,
    genre: json['genre'] as String?,
    releaseDate: json['release_date'] as String?,
  );
}
