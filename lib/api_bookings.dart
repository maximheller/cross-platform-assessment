import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:assessment/models/booking.dart';
import 'package:assessment/services/booking_service.dart';
import 'package:assessment/booking_detail.dart';

class ApiBookingsScreen extends StatefulWidget {
  const ApiBookingsScreen({super.key, required this.title});

  final String title;

  @override
  _ApiBookingsScreenState createState() => _ApiBookingsScreenState();
}

class _ApiBookingsScreenState extends State<ApiBookingsScreen> {
  late final BookingService _bookingService;
  late Future<List<Booking>> _bookingsFuture;
  late final http.Client _client;



  @override
  void initState() {
    super.initState();
    _client = http.Client();
    _bookingService = BookingService(
      client: _client
    );

    _bookingsFuture = _bookingService.fetchBookings();
  }

  @override
  void dispose() {
    super.dispose();
    _client.close();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),

      body: FutureBuilder<List<Booking>>(
        future: _bookingsFuture, 
        builder: (context, snapshot) {
          if(snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          if(snapshot.hasError) {
            return const Center(
              child: Text('Failed to load bookings')
            );
          }
          final bookings = snapshot.data;
          if(bookings == null || bookings.isEmpty) {
            return const Center(
              child: Text('No bookings found')
            );
          }

          return ListView.builder(
            itemCount: bookings.length,
            itemBuilder: (context, index) {
            final booking = bookings[index];

              return ListTile(
                title: Text(booking.subject),
                subtitle: Text(
                  '${booking.room} | '
                  '${booking.date} | ' 
                  '${booking.startTime} - ${booking.endTime}',
                ),
                leading: Icon(Icons.calendar_today_outlined),
                trailing: Icon(Icons.arrow_forward_ios),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingDetailScreen(
                        booking: booking,
                      ),
                    ),
                  );
                }

              );
            }
          );
        }
      )
    );
  }

}