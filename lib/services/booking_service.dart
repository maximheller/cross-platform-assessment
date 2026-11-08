import 'package:http/http.dart' as http;
import 'package:assessment/models/booking.dart';
import 'dart:convert';
import 'package:assessment/config/app_config.dart';

class BookingService {
  final http.Client client;

  BookingService({required this.client});

  Future<List<Booking>> fetchBookings() async {
    final url = Uri.https(
      'co2404-api.onrender.com',
      '/bookings',
      {'student_id': AppConfig.studentId},
    );

    final response = await client.get(url);

    if(response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      final List<Booking> bookingsFromAPI = data
      .map((item) => Booking.fromJson(item as Map<String, dynamic>))
      .toList(); 

      return bookingsFromAPI;

    } else {
      throw Exception('Failed to load bookings');
    }
  }


}