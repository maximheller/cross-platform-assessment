// will only display static data (to fulfill must have criteria)
import 'package:assessment/booking_detail.dart';
import 'package:flutter/material.dart';
import 'package:assessment/data/dummy_bookings.dart';

class StaticData extends StatefulWidget {
  const StaticData({
    super.key, 
    required this.title, 
    });

  final String title;

  @override
  StaticDataTab createState() => StaticDataTab();
}

class StaticDataTab extends State<StaticData> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
        title: Text(widget.title),
      ),

      body: ListView.builder(
        itemCount: dummyBookings.length,
        itemBuilder: (context, index) {
        final booking = dummyBookings[index];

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

    );
  }
}