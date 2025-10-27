import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

/// Automatically select the appropriate base URL based on platform
String get baseUrl {
  if (Platform.isAndroid && !kIsWeb) {
    return 'http://10.0.2.2:5000';  // Android emulator
  }
  // Use 127.0.0.1 for desktop/web to avoid potential localhost name resolution or IPv6 issues on Windows
  return 'http://127.0.0.1:5000';    // Desktop/Web
}

class ApiService {
  /// Login user and return response containing token
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final uri = Uri.parse('$baseUrl/auth/login');
    try {
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Request timed out'),
      );

      if (res.statusCode == 200) {
        return json.decode(res.body);
      } else {
        throw Exception('Login failed (status ${res.statusCode}): ${res.body}');
      }
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  /// Register new user and return response
  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final uri = Uri.parse('$baseUrl/auth/register');
    try {
      debugPrint('Sending registration request to: $uri');
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
        }),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Request timed out'),
      );

      if (res.statusCode == 201) {
        return json.decode(res.body);
      } else {
        throw Exception('Registration failed (status ${res.statusCode}): ${res.body}');
      }
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  static Future<List<Movie>> getMovies() async {
    final uri = Uri.parse('$baseUrl/movies');
    try {
        debugPrint('Fetching movies from: $uri');
      final res = await http.get(uri).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Request timed out'),
      );

      if (res.statusCode == 200) {
        final List<dynamic> data = json.decode(res.body);
          debugPrint('Received movies data: ${res.body}');
        return data.map((e) => Movie.fromJson(e as Map<String, dynamic>)).toList();
      } else {
          debugPrint('Failed to load movies. Status: ${res.statusCode}, Body: ${res.body}');
        throw Exception('Failed to load movies (status ${res.statusCode}): ${res.body}');
      }
    } catch (e) {
        debugPrint('Error parsing movies: $e');
      throw Exception('Failed to load movies: $e');
    }
  }

  /// Get showtimes for a movie
  static Future<List<dynamic>> getShowtimes(int movieId) async {
    final uri = Uri.parse('$baseUrl/showtimes?movie_id=$movieId');
    try {
      debugPrint('Fetching showtimes from: $uri');
      final res = await http.get(uri).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Request timed out'),
      );

      if (res.statusCode == 200) {
        final List<dynamic> data = json.decode(res.body);
        return data;
      } else {
        throw Exception('Failed to load showtimes (status ${res.statusCode}): ${res.body}');
      }
    } catch (e) {
      throw Exception('Failed to load showtimes: $e');
    }
  }

  /// Returns true if booking succeeded (HTTP 200 or 201)
  static Future<bool> bookSeats({
    required int userId,
    required int showtimeId,
    required List<int> seats,
  }) async {
    final uri = Uri.parse('$baseUrl/bookings/book');
    final requestBody = {
      'user_id': userId,
      'showtime_id': showtimeId,
      'seats': seats,
    };
    
    debugPrint('Sending booking request to: $uri');
    debugPrint('Request body: ${json.encode(requestBody)}');

    try {
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Request timed out'),
      );

      debugPrint('Booking response status: ${res.statusCode}');
      debugPrint('Booking response body: ${res.body}');

      if (res.statusCode == 200 || res.statusCode == 201) {
        return true;
      }

      // Try to parse error message from response
      try {
        final errorData = json.decode(res.body);
        if (errorData.containsKey('msg')) {
          throw Exception(errorData['msg']);
        } else if (errorData.containsKey('errors')) {
          throw Exception(errorData['errors'].toString());
        }
      } catch (_) {
        // If we can't parse the error, throw the raw response
        throw Exception('Booking failed (status ${res.statusCode}): ${res.body}');
      }
      
      throw Exception('Booking failed with status ${res.statusCode}');
    } catch (e) {
      debugPrint('Booking error: $e');
      rethrow;
    }
  }
}