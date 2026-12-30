import 'package:assessment/services/booking_cache_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:assessment/models/booking.dart';
import 'package:assessment/services/booking_service.dart';
import 'package:assessment/booking_detail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:assessment/auth/auth_service.dart';

class ApiBookingsScreen extends StatefulWidget {
  const ApiBookingsScreen({super.key, required this.title});

  final String title;

  @override
  State<ApiBookingsScreen> createState() => _ApiBookingsScreenState();
}

class _ApiBookingsScreenState extends State<ApiBookingsScreen> {
  late final BookingService _bookingService;
  late Future<List<Booking>> _bookingsFuture;
  late final http.Client _client;
  late final BookingCacheService _cacheService;
  bool _isRefreshing = false;
  DateTime? _lastUpdated;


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

  Future<void> _checkAccess() async {
    final user = AuthService.instance.currentUser;

    if (user == null) {
      throw StateError('Log in first');
    }

    final studentId = await AuthService.instance.loadStudentId();

    if (!mounted || AuthService.instance.currentUser?.uid != user.uid) {
      throw StateError('User session changed');
    }

    if (studentId == null || studentId.trim().isEmpty) {
      throw StateError('Add a student ID');
    }
  }

  Future<List<Booking>> _loadBookings() async {
    await _checkAccess();

    var cachedData = await _cacheService.loadCache();
    if (cachedData != null) {
      _lastUpdated = cachedData.lastUpdated;
      return cachedData.bookings;
    }

    final apiBookings = await _bookingService.fetchBookings();
    _lastUpdated = await _cacheService.saveCache(apiBookings);
    return apiBookings;
  }


  Future<List<Booking>> _refreshBookings() async {
    await _checkAccess();

    setState(() {
      _isRefreshing = true;
    });

    try {
      final apiBookings = await _bookingService.fetchBookings();

      try {
        //Update local cache with the latest booking data
        _lastUpdated = await _cacheService.saveCache(apiBookings);
      } catch (e) {
        _lastUpdated = null;
        //Caching failure will not prevent fresh API data from being displayed
        debugPrint('Failed to cache bookings: $e');
      }

      return apiBookings;

    } catch (e) {
      //If API request fails, attempt to recover using cached data
      final cachedData = await _cacheService.loadCache();

      if (cachedData != null) {
        _lastUpdated = cachedData.lastUpdated;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Refresh failed. Showing cached bookings.'),
            ),
          );
        }

        return cachedData.bookings;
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

  String _formatTimestamp(DateTime timestamp) {
    final localTime = timestamp.toLocal();
    //uses intl package for custom datetime formatting
    return DateFormat('dd MMM yyyy, HH:mm').format(localTime);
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

          if (snapshot.hasError) {

            // snapshot.error is stored in a local variable so dart can promote its type
            // from Object? to StateError after the "is StateError" check
            // Without it, accessing error.message would require an explicit cast ("as")
            final error = snapshot.error;
            String message = 'Failed to load bookings';

            if (error is StateError &&
                (error.message == 'Log in first' ||
                error.message == 'Add a student ID')) {
              message = error.message;
            }

            return Center(
              child: Text(message),
            );
          }

          final bookings = snapshot.data;
          if(bookings == null || bookings.isEmpty) {
            return const Center(
              child: Text('No bookings found')
            );
          }

          return Column(
            children: [
              //Collection-if: 
              //conditionally include widget in the children list (no curly braces needed)
              if(_lastUpdated != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    // ! asserts that _lastUpdated is non-null
                    'Last updated: ${_formatTimestamp(_lastUpdated!)}'
                  )
                ),

              Expanded(
                child: ListView.builder(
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
                )
              )
            ],
          );

        }
      )
    );
  }

}