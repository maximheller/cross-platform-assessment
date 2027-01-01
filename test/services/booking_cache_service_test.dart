import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:assessment/services/booking_cache_service.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:assessment/models/booking.dart';

//test names may be slightly innacurate because lastUpdated functionality was added

const testUid = 'test-user-123';

void main () {
  test('loadCache returns null when cache is empty', () async {
    // Arrange
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final prefs = SharedPreferencesAsync();
    final cacheService = BookingCacheService(prefs: prefs);

    // Act
    final loadedBookings = await cacheService.loadCache(testUid);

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
    final savedAt = await cacheService.saveCache(testUid, bookings);
    final loadedCache = await cacheService.loadCache(testUid);

    // Assert
    expect(loadedCache, isNotNull);
    final restoredCache = loadedCache!;

    expect(restoredCache.bookings.length, 1);
    expect(restoredCache.bookings[0].id, 1);
    expect(restoredCache.bookings[0].date, '2026-11-09');
    expect(restoredCache.bookings[0].dayOfWeek, 'Monday');
    expect(restoredCache.bookings[0].room, 'CM006');
    expect(restoredCache.bookings[0].period, 2);
    expect(restoredCache.bookings[0].startTime, '10:00');
    expect(restoredCache.bookings[0].endTime, '11:00');
    expect(restoredCache.bookings[0].subject, 'Cross Platform Development');
    expect(restoredCache.bookings[0].lecturer, 'Prof. Smith');
    expect(restoredCache.bookings[0].studentGroup, 'CO2404-A');

    expect(restoredCache.lastUpdated, savedAt);
  });

  test('loadBookings returns empty list when empty list was saved', () async {
    // Arrange
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final prefs = SharedPreferencesAsync();
    final cacheService = BookingCacheService(prefs: prefs);

    const List<Booking> emptyListOfBookings = [];

    // Act
    await cacheService.saveCache(testUid, emptyListOfBookings);
    final loadedEmptyList = await cacheService.loadCache(testUid);

    // Assert
    expect(loadedEmptyList, isNotNull);
    expect(loadedEmptyList!.bookings, isEmpty);
  });


  test('cached bookings are seperated by Firebase UID', () async {
    //Arrange
    final service = BookingCacheService(prefs: SharedPreferencesAsync());

    const userIdA = 'test-account-A';
    const userIdB = 'test-account-B';

    //Act
    await service.saveCache(userIdA, []);
    
    final cacheA = await service.loadCache(userIdA);
    final cacheB = await service.loadCache(userIdB);

    //Assert
    expect(cacheA, isNotNull);
    expect(cacheB, isNull);

  });

}