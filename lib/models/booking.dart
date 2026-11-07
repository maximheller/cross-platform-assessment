class Booking {
  final int id;
  final String date;
  final String dayOfWeek;
  final String room;
  final int period;
  final String startTime;
  final String endTime;
  final String subject;
  final String lecturer;
  final String studentGroup;

  const Booking({
    required this.id,
    required this.date,
    required this.dayOfWeek,
    required this.room,
    required this.period,
    required this.startTime,
    required this.endTime,
    required this.subject,
    required this.lecturer,
    required this.studentGroup,
  });
}
