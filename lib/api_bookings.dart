import 'package:assessment/services/booking_cache_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:assessment/models/booking.dart';
import 'package:assessment/services/booking_service.dart';
import 'package:assessment/booking_detail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:assessment/auth/auth_service.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';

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
  late final String? _screenUid;
  late final StreamSubscription<User?> _authSubscription;


  @override
  void initState() {
    super.initState();
    //_screenUid holds the firebase user that was signed in when the screen was opened
    _screenUid = AuthService.instance.currentUser?.uid;

    //listen to authStateChanges, and check whether the signed in user changed
    _authSubscription = AuthService.instance.authStateChanges.listen((user) {
      if (!mounted || user?.uid == _screenUid) return;

      //return home
      Navigator.of(context).popUntil((route) => route.isFirst);
    });

    _client = http.Client();
    _bookingService = BookingService(
      client: _client
    );

    _cacheService = BookingCacheService(prefs: SharedPreferencesAsync());
    _bookingsFuture = _loadBookings();
  }

  //named record
  //(allows the function to return multiple values together, without creating a seperate class)
  Future<({String uid, String studentId})> _checkAccess() async {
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

    return (uid: user.uid, studentId: studentId);
  }

  //throw error if the screen was removed or the account changed
  void _ensureSameAccount(String uid) {
    if(!mounted || AuthService.instance.currentUser?.uid != uid) {
      throw StateError('User session changed');
    }
  }

  //calling _ensureSameAccount() 3 times may not be optimal
  Future<List<Booking>> _loadBookings() async {
    final access = await _checkAccess();
    final uid = access.uid;
    final studentId = access.studentId;

    var cachedData = await _cacheService.loadCache(uid);
    _ensureSameAccount(uid);
    if (cachedData != null) {
      _lastUpdated = cachedData.lastUpdated;
      return cachedData.bookings;
    }

    final apiBookings = await _bookingService.fetchBookings(studentId: studentId);
    _ensureSameAccount(uid);

    //the timestamp should only be updated if the same account is still logged in
    final savedAt = await _cacheService.saveCache(uid, apiBookings);
    _ensureSameAccount(uid);
    _lastUpdated = savedAt;

    return apiBookings;
  }

  Future<List<Booking>> _refreshBookings() async {
    final access = await _checkAccess();
    final uid = access.uid;
    final studentId = access.studentId;

    setState(() {
      _isRefreshing = true;
    });

    try {
      final apiBookings = await _bookingService.fetchBookings(studentId: studentId);

      _ensureSameAccount(uid);
      DateTime? savedAt;

      try {
        //Update local cache with the latest booking data
        savedAt = await _cacheService.saveCache(uid, apiBookings);
      } catch (e) {
        //Caching failure will not prevent fresh API data from being displayed
        debugPrint('Failed to cache bookings: $e');
      }

      //the timestamp should only be updated if the same account is still logged in
      _ensureSameAccount(uid);
      _lastUpdated = savedAt;

      return apiBookings;

    } catch (e) {
      _ensureSameAccount(uid);

      //If API request fails, attempt to recover using cached data
      final cachedData = await _cacheService.loadCache(uid);

      _ensureSameAccount(uid);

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
    _authSubscription.cancel();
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