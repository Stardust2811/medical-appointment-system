import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/doctor_provider.dart';
import '../providers/appointment_provider.dart';
import '../styles/app_styles.dart';
import 'doctor_list_screen.dart';
import 'favorites_screen.dart';
import 'book_appointment_screen.dart';
import 'package:intl/intl.dart';

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final doctorProvider = Provider.of<DoctorProvider>(context);
    final appointmentProvider = Provider.of<AppointmentProvider>(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Добро пожаловать, ${userProvider.currentUser?.username ?? "Пользователь"}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await userProvider.logout();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
            ),
          ],
        ),
        body: TabBarView(
          children: [
            const DoctorListScreen(),
            const FavoritesScreen(),
            _buildMyAppointmentsTab(appointmentProvider, doctorProvider),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const BookAppointmentScreen()));
          },
          backgroundColor: AppStyles.primaryColor,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildMyAppointmentsTab(AppointmentProvider provider, DoctorProvider doctorProvider) {
  final appointments = provider.appointments;
  if (appointments.isEmpty) {
    return const Center(child: Text('У вас пока нет записей'));
  }
  return ListView.builder(
    itemCount: appointments.length,
    itemBuilder: (context, index) {
      final appointment = appointments[index];
      final doctor = doctorProvider.allDoctors.firstWhere((d) => d.id == appointment.doctorId);
      return Card(
        margin: const EdgeInsets.all(16),
        child: ListTile(
          title: Text(doctor.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(doctor.specialty),
              Text('Дата: ${DateFormat('dd.MM.yyyy').format(appointment.date)}'),
              Text('Время: ${appointment.time}'),
            ],
          ),
          trailing: IconButton(
            icon: const Icon(Icons.cancel, color: Colors.red),
            onPressed: () => _showCancelDialog(context, provider, appointment.id),
          ),
        ),
      );
    },
  );
}

  void _showCancelDialog(BuildContext context, AppointmentProvider provider, int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Отменить запись'),
        content: const Text('Вы уверены, что хотите отменить эту запись?'),
        actions: [
          TextButton(onPressed: Navigator.of(context).pop, child: const Text('Нет')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              provider.deleteAppointment(id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Запись отменена')),
              );
            },
            child: const Text('Да'),
          ),
        ],
      ),
    );
  }
}