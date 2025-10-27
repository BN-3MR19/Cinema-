import 'package:flutter/material.dart';
import '../models/movie.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final Movie movie;
  final String showTime;
  final List<int> seats;

  const BookingConfirmationScreen({
    super.key,
    required this.movie,
    required this.showTime,
    required this.seats,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Confirmed')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if ((movie.posterUrl ?? '').isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  movie.posterUrl ?? '',
                  width: 180,
                  height: 260,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 80, color: Colors.grey),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              '🎬 ${movie.title ?? ''}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text('Show Time: $showTime'),
            const SizedBox(height: 12),
            Text('Seats: ${seats.join(', ')}'),
            const SizedBox(height: 24),
            const SizedBox(height: 12),
            const Icon(
              Icons.check_circle_outline,
              color: Colors.green,
              size: 64,
            ),
            const SizedBox(height: 12),
            const Text(
              'Your booking is confirmed!',
              style: TextStyle(fontSize: 20, color: Colors.green),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Navigate back to the home screen, removing all routes in between
                Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}