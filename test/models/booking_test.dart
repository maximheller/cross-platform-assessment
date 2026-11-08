import 'package:flutter_test/flutter_test.dart';
import 'package:assessment/models/booking.dart';

void main() {
  test('fromJson correctly parses booking properties', () {
    // Arrange
    final Map<String, dynamic> json = {
      'id': 1, 
      'date': '2026-11-09', 
      'day_of_week': 'Monday', 
      'room': 'CM006', 
      'period': 2, 
      'start_time': '10:00', 
      'end_time': '11:00', 
      'subject': 'Cross Platform Development', 
      'lecturer': 'Prof. Smith', 
      'student_group': 'CO2404-A'
    };

    // Act
    Booking booking = Booking.fromJson(json);

    // Assert
    expect(booking.id, 1);
    expect(booking.date, '2026-11-09');
    expect(booking.dayOfWeek, 'Monday');
    expect(booking.room, 'CM006');
    expect(booking.period, 2);
    expect(booking.startTime, '10:00');
    expect(booking.endTime, '11:00');
    expect(booking.subject, 'Cross Platform Development');
    expect(booking.lecturer, 'Prof. Smith');
    expect(booking.studentGroup, 'CO2404-A');

  });
}