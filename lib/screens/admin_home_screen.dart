import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';
import '../providers/doctor_provider.dart';
import '../styles/app_styles.dart';
import 'doctor_form_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appointmentProvider = Provider.of<AppointmentProvider>(context);
    final doctorProvider = Provider.of<DoctorProvider>(context);
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Админка'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.notifications), text: 'Уведомления'),
              Tab(icon: Icon(Icons.calendar_today), text: 'Записи'),
              Tab(icon: Icon(Icons.medical_services), text: 'Врачи'),
              Tab(icon: Icon(Icons.favorite), text: 'Избранное'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildNotificationsTab(appointmentProvider),
            _buildAppointmentsTab(appointmentProvider, context),
            _buildDoctorsManagementTab(doctorProvider, context),
            _buildFavoritesTab(doctorProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsTab(AppointmentProvider provider) {
    return ListView.builder(
      itemCount: provider.notifications.length,
      itemBuilder: (context, index) {
        final notification = provider.notifications[index];
        return ListTile(
          title: Text(notification.message),
          subtitle: Text(notification.date),
          tileColor: notification.isSeen ? null : AppStyles.primaryColor.withOpacity(0.1),
        );
      },
    );
  }

  Widget _buildAppointmentsTab(AppointmentProvider provider, BuildContext context) {
    return ListView.builder(
      itemCount: provider.appointments.length,
      itemBuilder: (context, index) {
        final appointment = provider.appointments[index];
        return Card(
          margin: AppStyles.defaultPadding,
          child: ListTile(
            title: Text(appointment.patientName),
            subtitle: Text('${DateFormat('dd.MM.yyyy').format(appointment.date)} ${appointment.time}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => provider.deleteAppointment(appointment.id),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDoctorsManagementTab(DoctorProvider provider, BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: AppStyles.defaultPadding,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DoctorFormScreen())),
            icon: const Icon(Icons.add),
            label: const Text('Добавить врача'),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: provider.allDoctors.length,
            itemBuilder: (context, index) {
              final doctor = provider.allDoctors[index];
              return Card(
                child: ListTile(
                  title: Text(doctor.name),
                  subtitle: Text(doctor.specialty),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorFormScreen(doctor: doctor))),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => provider.deleteDoctor(doctor.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFavoritesTab(DoctorProvider provider) {
    return ListView.builder(
      itemCount: provider.favorites.length,
      itemBuilder: (context, index) {
        final doctor = provider.favorites[index];
        return Card(
          margin: AppStyles.defaultPadding,
          child: ListTile(
            title: Text(doctor.name),
            subtitle: Text(doctor.specialty),
          ),
        );
      },
    );
  }
}