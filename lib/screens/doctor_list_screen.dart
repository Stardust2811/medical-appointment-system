import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/doctor_provider.dart';
import '../screens/doctor_detail_screen.dart';

class DoctorListScreen extends StatelessWidget {
  const DoctorListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final doctorProvider = Provider.of<DoctorProvider>(context);
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: doctorProvider.displayedDoctors.length,
            itemBuilder: (context, index) {
              final doctor = doctorProvider.displayedDoctors[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(doctor.name),
                  subtitle: Text(doctor.specialty),
                  trailing: IconButton(
                    icon: Icon(
                      doctor.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      doctorProvider.toggleFavorite(doctor.id);
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: doctor)),
                    );
                  },
                ),
              );
            },
          ),
        ),
        if (doctorProvider.displayedDoctors.length < doctorProvider.allDoctors.length)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: doctorProvider.loadMore,
              child: const Text('Показать ещё'),
            ),
          )
      ],
    );
  }
}