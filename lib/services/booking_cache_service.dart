import 'dart:convert';

import 'package:assessment/models/booking.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookingCacheService {
  final SharedPreferencesAsync _prefs;
  static const String _bookingsKey = 'cached_bookings';

  //: _prefs = prefs is an initializer list
  //Reason for it: Inject SharedPreferences while keeping the field private.
  BookingCacheService({
    required SharedPreferencesAsync prefs,
  }) : _prefs = prefs;
  

  Future<void> saveBookings(List<Booking> bookings) async {
    final bookingsJson = bookings
    .map((booking) => booking.toJson())
    .toList();

    final jsonString = jsonEncode(bookingsJson);
    
    await _prefs.setString(_bookingsKey, jsonString);
  }

  Future<List<Booking>?> loadBookings() async {
    final savedBookings = await _prefs.getString(_bookingsKey);
    if(savedBookings == null) {
      return null;
    }

    final List<dynamic> decodedBookings = jsonDecode(savedBookings);

    final List<Booking> bookingsFromCache = decodedBookings
    .map((item) => Booking.fromJson(item as Map<String, dynamic>))
    .toList();

    return bookingsFromCache;
  }



}