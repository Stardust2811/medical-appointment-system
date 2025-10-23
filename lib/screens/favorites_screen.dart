import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/doctor_provider.dart';
import 'doctor_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = Provider.of<DoctorProvider>(context).favorites;
    return Scaffold(
      appBar: AppBar(title: const Text('Избранное')),
      body: favorites.isEmpty
          ? const Center(child: Text('Нет избранных врачей'))
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final doctor = favorites[index];
                return ListTile(
                  title: Text(doctor.name),
                  subtitle: Text(doctor.specialty),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: doctor)));
                  },
                );
              },
            ),
    );
  }
}