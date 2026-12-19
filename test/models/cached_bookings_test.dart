import 'package:flutter_test/flutter_test.dart';
import 'package:assessment/models/cached_bookings.dart';
import 'package:assessment/models/booking.dart';

void main() {
  test('CachedBookings preserves data after JSON conversion', () {
  // Arrange
  final timestamp = DateTime.utc(2026, 12, 18, 14, 30);
  const booking = Booking(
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
  );
  final cachedBookings = CachedBookings(
    lastUpdated: timestamp, 
    bookings: [booking]
  );

  // Act
  final jsonBookings = cachedBookings.toJson();
  //factory constructors are called using the class name, not an existing object
  final restoredBookings = CachedBookings.fromJson(jsonBookings);

  // Assert
  expect(restoredBookings.lastUpdated, timestamp);
  expect(restoredBookings.bookings.length, 1);

  expect(restoredBookings.bookings[0].id, 1);
  expect(restoredBookings.bookings[0].date, '2026-11-09');
  expect(restoredBookings.bookings[0].dayOfWeek, 'Monday');
  expect(restoredBookings.bookings[0].room, 'CM006');
  expect(restoredBookings.bookings[0].period, 2);
  expect(restoredBookings.bookings[0].startTime, '10:00');
  expect(restoredBookings.bookings[0].endTime, '11:00');
  expect(restoredBookings.bookings[0].subject, 'Cross Platform Development');
  expect(restoredBookings.bookings[0].lecturer, 'Prof. Smith');
  expect(restoredBookings.bookings[0].studentGroup, 'CO2404-A');

  //this expect can also be additionally used or used insted
  expect(restoredBookings.bookings[0].studentGroup, cachedBookings.bookings[0].studentGroup);
  });
}