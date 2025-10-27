import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'seat_selection_screen.dart';
import '../models/movie.dart';

class MovieDetailsScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailsScreen({super.key, required this.movie});

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  bool loading = true;
  List<dynamic> showtimes = [];

  @override
  void initState() {
    super.initState();
    _loadShowtimes();
  }

  Future<void> _loadShowtimes() async {
    try {
      final data = await ApiService.getShowtimes(widget.movie.id);
      setState(() {
        showtimes = data;
        loading = false;
      });
    } catch (e) {
      debugPrint('Failed to load showtimes: $e');
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.movie.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if ((widget.movie.posterUrl ?? '').isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  widget.movie.posterUrl ?? '',
                  width: double.infinity,
                  height: 300,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 100, color: Colors.grey),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              widget.movie.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.movie.description ?? 'No description available.',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            const Text(
              'Available Showtimes:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            loading
                ? const CircularProgressIndicator()
                : Wrap(
                    spacing: 8,
                    children: showtimes.map((s) {
                      final label = s['start_at'] ?? s['id'].toString();
                      return ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SeatSelectionScreen(
                                movie: widget.movie,
                                showTime: label,
                                showtimeId: s['id'] as int,
                              ),
                            ),
                          );
                        },
                        child: Text(label.toString()),
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
    );
  }
}