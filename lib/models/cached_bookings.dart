import 'booking.dart';

class CachedBookings {
  final DateTime lastUpdated;
  final List<Booking> bookings;

  const CachedBookings({
    required this.lastUpdated,
    required this.bookings
  });

  //factory constructors are called using the class name, not an existing object
  factory CachedBookings.fromJson(Map<String, dynamic> json) {
    return CachedBookings(
        lastUpdated: DateTime.parse(json['last_updated']),
        //lastUpdated may have to be converted using .toLocal() when displaying
        bookings: (json['bookings'] as List<dynamic>)
        .map((item) => Booking.fromJson(item as Map<String, dynamic>))
        .toList()
    );
  }

  Map<String, dynamic> toJson() {
    return {
        //toUtc() is also used in saveCache, but additionally ensures UTC storage
        'last_updated': lastUpdated.toUtc().toIso8601String(),
        'bookings': bookings.map((booking) => booking.toJson()).toList()
    };
  }


}
