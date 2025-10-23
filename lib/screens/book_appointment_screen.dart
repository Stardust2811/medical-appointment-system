import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';
import '../providers/doctor_provider.dart';
import '../models/appointment.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedTime;
  int? _selectedDoctorId;
  bool _isSubmitting = false;

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null || _selectedTime == null || _selectedDoctorId == null) return;

    setState(() => _isSubmitting = true);

    final appointmentProvider = Provider.of<AppointmentProvider>(context, listen: false);
    Provider.of<DoctorProvider>(context, listen: false);

    if (appointmentProvider.isTimeSlotTaken(_selectedDoctorId!, _selectedDate!, _selectedTime!)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Это время занято')),
        );
      }
      setState(() => _isSubmitting = false);
      return;
    }

    final newAppointment = Appointment(
      id: DateTime.now().millisecondsSinceEpoch,
      doctorId: _selectedDoctorId!,
      patientName: _nameController.text,
      date: _selectedDate!,
      time: _selectedTime!,
    );

    appointmentProvider.addAppointment(newAppointment);

    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      Navigator.pop(context);
      Navigator.pushReplacementNamed(context, '/user');
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Запись создана')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctorProvider = Provider.of<DoctorProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Записаться к врачу')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Ваше имя')),
              const SizedBox(height: 20),
              DropdownButtonFormField<int>(
                value: _selectedDoctorId,
                items: doctorProvider.allDoctors.map((d) =>
                    DropdownMenuItem(value: d.id, child: Text(d.name))).toList(),
                onChanged: (v) => setState(() => _selectedDoctorId = v),
                decoration: const InputDecoration(labelText: 'Выберите врача'),
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Дата записи'),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          _selectedDate == null ? 'Выберите дату' : DateFormat('dd.MM.yyyy').format(_selectedDate!)),
                      const Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedTime,
                items: ['09:00', '11:00', '14:00', '16:00']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedTime = v),
                decoration: const InputDecoration(labelText: 'Выберите время'),
              ),
              const SizedBox(height: 30),
              _isSubmitting
                  ? const CircularProgressIndicator()
                  : ElevatedButton(onPressed: _submit, child: const Text('Записаться')),
            ],
          ),
        ),
      ),
    );
  }
}