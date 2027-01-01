import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:assessment/services/booking_service.dart';

const testStudentId = '12345';

void main() {
  test('fetchBookings throws exception when API request fails', () async {
    // Arrange
    final client = MockClient((request) async {
      return http.Response('Internal Server Error', 500);
    });

    final service = BookingService(client: client);

    // Act and Assert
    await expectLater(service.fetchBookings(studentId: testStudentId), throwsException);

    client.close();
  });

  test('fetchBookings returns empty list when API has no bookings', () async {
  // Arrange
  final client = MockClient((request) async {
    return http.Response('[]', 200);
  });

  final service = BookingService(client: client);

  final bookings = await service.fetchBookings(studentId: testStudentId);

  // Act and Assert
  expect(bookings, isEmpty);

  client.close();
  });

  test('fetchBookings returns bookings when API request succeeds', () async {
  // Arrange
  final jsonResponse = '''
  [
    {
      "id": 1,
      "date": "2026-11-09", 
      "day_of_week": "Monday", 
      "room": "CM006", 
      "period": 2, 
      "start_time": "10:00", 
      "end_time": "11:00", 
      "subject": "Cross Platform Development", 
      "lecturer": "Prof. Smith", 
      "student_group": "CO2404-A"
    }
  ]
  ''';
  final client = MockClient((request) async {
  return http.Response(jsonResponse, 200);
  });

  addTearDown(client.close);

  final service = BookingService(client: client);

  // Act
  final bookings = await service.fetchBookings(studentId: testStudentId);

  // Assert
  expect(bookings.length, 1);
  expect(bookings[0].id, 1);
  expect(bookings[0].date, '2026-11-09');
  expect(bookings[0].dayOfWeek, 'Monday');
  expect(bookings[0].room, 'CM006');
  expect(bookings[0].period, 2);
  expect(bookings[0].startTime, '10:00');
  expect(bookings[0].endTime, '11:00');
  expect(bookings[0].subject, 'Cross Platform Development');
  expect(bookings[0].lecturer, 'Prof. Smith');
  expect(bookings[0].studentGroup, 'CO2404-A');
  });

  test('fetchBookings sends the student ID to the API', () async {
    //Arrange
    const studentId = '12345678';

    final client = MockClient((request) async {
      //Assert
      expect(request.url.queryParameters['student_id'], studentId);

      return http.Response('[]', 200);
    });

    addTearDown(client.close);

    final service = BookingService(client: client);

    //Act
    await service.fetchBookings(studentId: studentId);
  }); 
}