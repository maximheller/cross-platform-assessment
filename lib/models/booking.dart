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

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      date: json['date'],
      dayOfWeek: json['day_of_week'],
      room: json['room'],
      period: json['period'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      subject: json['subject'],
      lecturer: json['lecturer'],
      studentGroup: json['student_group'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'day_of_week': dayOfWeek,
      'room': room,
      'period': period,
      'start_time': startTime,
      'end_time': endTime,
      'subject': subject,
      'lecturer': lecturer,
      'student_group': studentGroup,
    };
  }
}
