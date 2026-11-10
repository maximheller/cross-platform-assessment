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

  test('toJson correctly converts Booking to a map', () {
  // Arrange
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

  // Act
  final json = booking.toJson();

  // Assert
  expect(json['id'], 1);
  expect(json['date'], '2026-11-09');
  expect(json['day_of_week'], 'Monday');
  expect(json['room'], 'CM006');
  expect(json['period'], 2);
  expect(json['start_time'], '10:00');
  expect(json['end_time'], '11:00');
  expect(json['subject'], 'Cross Platform Development');
  expect(json['lecturer'], 'Prof. Smith');
  expect(json['student_group'], 'CO2404-A');

});
}