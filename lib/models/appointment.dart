import 'package:intl/intl.dart';

class Appointment {
  final int id;
  final int doctorId;
  final String patientName;
  final DateTime date;
  final String time;

  Appointment({
    required this.id,
    required this.doctorId,
    required this.patientName,
    required this.date,
    required this.time,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      doctorId: json['doctorId'],
      patientName: json['patientName'],
      date: DateFormat('dd.MM.yyyy').parse(json['date']),
      time: json['time'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctorId': doctorId,
      'patientName': patientName,
      'date': DateFormat('dd.MM.yyyy').format(date),
      'time': time,
    };
  }
}