import 'dart:convert';

import 'package:assessment/models/booking.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:assessment/models/cached_bookings.dart';

class BookingCacheService {
  final SharedPreferencesAsync _prefs;
  static const String _bookingsKey = 'cached_bookings';

  //: _prefs = prefs is an initializer list
  //Reason for it: Inject SharedPreferences while keeping the field private.
  //this is deliberate, the lint here can be ignored  (lint can also be supressed)
  BookingCacheService({
    required SharedPreferencesAsync prefs,
  }) : _prefs = prefs;
  

  Future<DateTime> saveCache(List<Booking> bookings) async {
    final cachedBookings = CachedBookings(
      //.toUtc() is also used in toJson(), might seem redundant but still ensures consistency
      lastUpdated: DateTime.now().toUtc(),
      bookings: bookings
    );

    final jsonString = jsonEncode(cachedBookings.toJson());
    
    await _prefs.setString(_bookingsKey, jsonString);

    return cachedBookings.lastUpdated;
  }

  Future<CachedBookings?> loadCache() async {
    final savedBookings = await _prefs.getString(_bookingsKey);
    if(savedBookings == null) {
      return null;
    }

    final Map<String, dynamic> decodedCache = jsonDecode(savedBookings);

    final bookingsFromCache = CachedBookings.fromJson(decodedCache);
    
    return bookingsFromCache;
  }



}