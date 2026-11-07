import 'package:assessment/models/booking.dart';
import 'package:flutter/material.dart';

class BookingDetailScreen extends StatelessWidget {
  final Booking booking;

  const BookingDetailScreen({
    super.key,
    required this.booking
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      title: Text(booking.subject),
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            Text(booking.room),
            Text(booking.date),
            Text(booking.startTime),
            Text(booking.endTime),
            Text(booking.dayOfWeek),
            Text(booking.period.toString()),
            Text(booking.lecturer),
            Text(booking.studentGroup),
          ],
        ),
      ) 
      

    );
  }
}
