import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/doctor_provider.dart';
import '../models/doctor.dart';

class DoctorFormScreen extends StatefulWidget {
  final Doctor? doctor;
  const DoctorFormScreen({super.key, this.doctor});

  @override
  State<DoctorFormScreen> createState() => _DoctorFormScreenState();
}

class _DoctorFormScreenState extends State<DoctorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    if (widget.doctor != null) {
      _nameController.text = widget.doctor!.name.trim();
      _specialtyController.text = widget.doctor!.specialty.trim();
      _descriptionController.text = widget.doctor!.description.trim();
      _imageUrlController.text = widget.doctor!.imageUrl.trim();
    }
    super.initState();
  }

  Future<void> _saveDoctor() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final newDoctor = Doctor(
      id: widget.doctor?.id ?? 0,
      name: _nameController.text.trim(),
      specialty: _specialtyController.text.trim(),
      description: _descriptionController.text.trim(),
      imageUrl: _imageUrlController.text.trim(),
      isFavorite: widget.doctor?.isFavorite ?? false,
    );

    final provider = Provider.of<DoctorProvider>(context, listen: false);
    if (widget.doctor == null) {
      provider.addDoctor(newDoctor);
    } else {
      provider.updateDoctor(widget.doctor!.id, newDoctor);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сохранено')),
      );
      Navigator.pop(context);
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.doctor == null ? 'Добавить врача' : 'Редактировать')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Имя'),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Введите имя';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _specialtyController,
                decoration: const InputDecoration(labelText: 'Специальность'),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Введите специальность';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Описание'),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Введите описание';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(labelText: 'URL изображения'),
              ),
              const SizedBox(height: 32),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _saveDoctor,
                      child: const Text('Сохранить'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}