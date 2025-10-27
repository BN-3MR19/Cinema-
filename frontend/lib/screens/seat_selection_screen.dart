import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import 'booking_confirmation_screen.dart';
import '../models/movie.dart';
import '../providers/auth_provider.dart';

class SeatSelectionScreen extends StatefulWidget {
  final Movie movie;
  final String showTime;
  final int showtimeId;

  const SeatSelectionScreen({
    super.key,
    required this.movie,
    required this.showTime,
    required this.showtimeId,
  });

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final List<int> selectedSeats = [];

  void toggleSeat(int seat) {
    setState(() {
      if (selectedSeats.contains(seat)) {
        selectedSeats.remove(seat);
      } else {
        selectedSeats.add(seat);
      }
    });
  }

  Future<void> confirmBooking() async {
    if (!mounted) return;
    
    final auth = context.read<AuthProvider>();
    final userId = auth.userId;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to book tickets')),
      );
      return;
    }

    if (selectedSeats.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one seat')),
      );
      return;
    }

    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Dialog(
            backgroundColor: Colors.transparent,
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Booking your seats...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          );
        },
      );

      debugPrint('Attempting to book seats: $selectedSeats');
      final success = await ApiService.bookSeats(
        userId: userId,
        showtimeId: widget.showtimeId,
        seats: selectedSeats,
      );

      if (!mounted) return;

      // Close loading dialog
      Navigator.of(context).pop();

      if (success) {
        debugPrint('Booking successful');
        await Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BookingConfirmationScreen(
              movie: widget.movie,
              showTime: widget.showTime,
              seats: selectedSeats,
            ),
          ),
        );
      } else {
        throw Exception('Booking failed: Unknown error');
      }
    } catch (e) {
      if (!mounted) return;
      
      // Close loading dialog if still showing
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      String errorMessage = e.toString();
      if (errorMessage.contains('Exception:')) {
        errorMessage = errorMessage.replaceAll('Exception:', '').trim();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking failed: $errorMessage'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final seats = List.generate(30, (i) => i + 1);

    return Scaffold(
      appBar: AppBar(
        title: Text('Select Seats for ${widget.movie.title ?? "Movie"}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: seats.map((seat) {
                final isSelected = selectedSeats.contains(seat);
                return GestureDetector(
                  onTap: () => toggleSeat(seat),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.deepPurple : Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        seat.toString(),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: selectedSeats.isEmpty ? null : confirmBooking,
              child: const Text('Confirm Booking'),
            ),
          ],
        ),
      ),
    );
  }
}
