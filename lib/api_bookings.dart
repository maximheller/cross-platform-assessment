import 'package:assessment/services/booking_cache_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:assessment/models/booking.dart';
import 'package:assessment/services/booking_service.dart';
import 'package:assessment/booking_detail.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  late final BookingCacheService _cacheService;
  bool _isRefreshing = false;


  @override
  void initState() {
    super.initState();
    _client = http.Client();
    _bookingService = BookingService(
      client: _client
    );

    _cacheService = BookingCacheService(prefs: SharedPreferencesAsync());
    _bookingsFuture = _loadBookings();
  }

  Future<List<Booking>> _loadBookings() async {
    var cachedBookings = await _cacheService.loadBookings();
    if (cachedBookings != null) {
      return cachedBookings;
    }

    final apiBookings = await _bookingService.fetchBookings();
    await _cacheService.saveBookings(apiBookings);
    return apiBookings;
  }


  Future<List<Booking>> _refreshBookings() async {
    setState(() {
      _isRefreshing = true;
    });

    try {
      final apiBookings = await _bookingService.fetchBookings();

      try {
        //Update local cache with the latest booking data
        await _cacheService.saveBookings(apiBookings);
      } catch (e) {
        //Caching failure will not prevent fresh API data from being displayed
        debugPrint('Failed to cache bookings: $e');
      }

      return apiBookings;

    } catch (e) {
      //If API request fails, attempt to recover using cached data
      final cachedBookings = await _cacheService.loadBookings();

      if (cachedBookings != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Refresh failed. Showing cached bookings.'),
            ),
          );
        }

        return cachedBookings;
      }
      //No cached data available, propagate the original exception
      rethrow;

    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }


  void _onRefreshPressed() {
    final refreshFuture = _refreshBookings();

    setState(() {
      _bookingsFuture = refreshFuture;
    });
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Bookings',
            onPressed: _isRefreshing ? null : _onRefreshPressed,
          ),
        ],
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