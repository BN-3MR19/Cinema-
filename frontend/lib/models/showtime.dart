class Showtime {
  final int id;
  final int movieId;
  final int hallId;
  final DateTime startAt;
  final double price;

  Showtime({
    required this.id,
    required this.movieId,
    required this.hallId,
    required this.startAt,
    required this.price,
  });

  factory Showtime.fromJson(Map<String, dynamic> j) => Showtime(
    id: j['id'],
    movieId: j['movie_id'],
    hallId: j['hall_id'],
    startAt: DateTime.parse(j['start_at']),
    price: (j['price'] as num).toDouble(),
  );
}
