import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import '../models/appointment.dart';
import '../models/custom_notification.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppointmentProvider with ChangeNotifier {
  final List<Appointment> _appointments = [];
  final List<CustomNotification> _notifications = [];
  int _unseenNotificationsCount = 0;

  List<Appointment> get appointments => _appointments;
  List<CustomNotification> get notifications => _notifications;
  int get unseenNotificationsCount => _unseenNotificationsCount;

  void addAppointment(Appointment appointment) {
    _appointments.add(appointment);
    _addNotification(
      'Новая запись от ${appointment.patientName}',
      '${DateFormat('dd.MM.yyyy').format(appointment.date)} ${appointment.time}',
    );
    _saveAppointments();
    notifyListeners();
  }

  void _addNotification(String message, String date) {
    _notifications.insert(0, CustomNotification(
      id: DateTime.now().toString(),
      message: message,
      date: date,
    ));
    _unseenNotificationsCount++;
    notifyListeners();
  }

  void markNotificationsAsSeen() {
    for (var notification in _notifications) {
      notification.isSeen = true;
    }
    _unseenNotificationsCount = 0;
    notifyListeners();
  }

  bool isTimeSlotTaken(int doctorId, DateTime date, String time) {
    return _appointments.any((a) =>
        a.doctorId == doctorId &&
        DateFormat('dd.MM.yyyy').format(a.date) ==
            DateFormat('dd.MM.yyyy').format(date) &&
        a.time == time);
  }

  void deleteAppointment(int id) {
    _appointments.removeWhere((a) => a.id == id);
    _saveAppointments();
    notifyListeners();
  }

  Future<void> _saveAppointments() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('appointments', json.encode(_appointments.map((a) => a.toJson()).toList()));
  }

  Future<void> loadAppointments() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('appointments');
    if (jsonString != null && jsonString.isNotEmpty) {
      final List<dynamic> jsonData = json.decode(jsonString);
      _appointments.clear();
      _appointments.addAll(jsonData.map((a) => Appointment.fromJson(a)));
      notifyListeners();
    }
  }
}