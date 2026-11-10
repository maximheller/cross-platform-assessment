import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:assessment/services/booking_cache_service.dart';
import 'package:shared_preferences_platform_interface/types.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:assessment/models/booking.dart';

void main () {
  test('loadBookings returns null when cache is empty', () async {
    // Arrange
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final prefs = SharedPreferencesAsync();
    final cacheService = BookingCacheService(prefs: prefs);

    // Act
    final loadedBookings = await cacheService.loadBookings();

    // Assert
    expect(loadedBookings, isNull);
  });

  test('saveBookings and loadBookings preserve booking data', () async {
    // Arrange
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final prefs = SharedPreferencesAsync();
    final cacheService = BookingCacheService(prefs: prefs);

    const List<Booking> bookings = [ 
      Booking(
        id: 1, 
        date: '2026-11-09', 
        dayOfWeek: 'Monday', 
        room: 'CM006', 
        period: 2, 
        startTime: '10:00', 
        endTime: '11:00', 
        subject: 'Cross Platform Development', 
        lecturer: 'Prof. Smith', 
        studentGroup: 'CO2404-A'
      )
    ];

    // Act
    await cacheService.saveBookings(bookings);
    final loadedBookings = await cacheService.loadBookings();

    // Assert
    expect(loadedBookings, isNotNull);
    expect(loadedBookings!.length, 1);
    expect(loadedBookings[0].id, 1);
    expect(loadedBookings[0].date, '2026-11-09');
    expect(loadedBookings[0].dayOfWeek, 'Monday');
    expect(loadedBookings[0].room, 'CM006');
    expect(loadedBookings[0].period, 2);
    expect(loadedBookings[0].startTime, '10:00');
    expect(loadedBookings[0].endTime, '11:00');
    expect(loadedBookings[0].subject, 'Cross Platform Development');
    expect(loadedBookings[0].lecturer, 'Prof. Smith');
    expect(loadedBookings[0].studentGroup, 'CO2404-A');
  });

  test('loadBookings returns empty list when empty list was saved', () async {
    // Arrange
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final prefs = SharedPreferencesAsync();
    final cacheService = BookingCacheService(prefs: prefs);

    const List<Booking> emptyListOfBookings = [];

    // Act
    await cacheService.saveBookings(emptyListOfBookings);
    final loadedEmptyList = await cacheService.loadBookings();

    // Assert
    expect(loadedEmptyList, isNotNull);
    expect(loadedEmptyList, isEmpty);
  });

}