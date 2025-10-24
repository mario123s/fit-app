import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/activity.dart';
import '../services/db_service.dart';
import '../services/cloud_service.dart';
import '../theme/colors.dart';
import '../widgets/custom_button.dart';

class AddActivityScreen extends StatefulWidget {
  const AddActivityScreen({super.key});

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final DBService _db = DBService.instance;
  final CloudService _cloud = CloudService();

  String _selectedType = Activity.types[0];
  String _selectedIntensity = Activity.intensityLevels[1];
  DateTime _startTime = DateTime.now();
  DateTime _endTime = DateTime.now().add(const Duration(hours: 1));
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _distanceController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  bool _isLoading = false;
  UserProfile? _userProfile;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _updateDuration();
  }

  @override
  void dispose() {
    _durationController.dispose();
    _distanceController.dispose();
    _stepsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    final profile = await _db.getUserProfile();
    setState(() => _userProfile = profile);
  }

  void _updateDuration() {
    final duration = _endTime.difference(_startTime).inMinutes;
    _durationController.text = duration.toString();
  }

  Future<void> _selectTime(BuildContext context, bool isStart) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(isStart ? _startTime : _endTime),
    );

    if (picked != null) {
      setState(() {
        final now = DateTime.now();
        if (isStart) {
          _startTime = DateTime(
            now.year,
            now.month,
            now.day,
            picked.hour,
            picked.minute,
          );
          // Asegurar que el fin sea después del inicio
          if (_endTime.isBefore(_startTime)) {
            _endTime = _startTime.add(const Duration(hours: 1));
          }
        } else {
          _endTime = DateTime(
            now.year,
            now.month,
            now.day,
            picked.hour,
            picked.minute,
          );
          // Asegurar que el fin sea después del inicio
          if (_endTime.isBefore(_startTime)) {
            _endTime = _startTime.add(const Duration(hours: 1));
          }
        }
        _updateDuration();
      });
    }
  }

  Future<void> _saveActivity() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final duration = int.parse(_durationController.text);
      final distance = _distanceController.text.isNotEmpty
          ? double.parse(_distanceController.text)
          : null;
      final steps = _stepsController.text.isNotEmpty
          ? int.parse(_stepsController.text)
          : null;

      final calories = Activity.calculateCalories(
        type: _selectedType,
        durationMinutes: duration,
        intensity: _selectedIntensity,
        userWeight: _userProfile?.weight,
      );

      final activity = Activity(
        type: _selectedType,
        startTime: _startTime,
        endTime: _endTime,
        durationMinutes: duration,
        intensity: _selectedIntensity,
        distance: distance,
        steps: steps,
        caloriesBurned: calories,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      // Guardar en base de datos local
      await _db.createActivity(activity);

      // Intentar sincronizar con la nube
      if (_cloud.isConfigured()) {
        await _cloud.syncActivity(activity);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Actividad guardada exitosamente'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Actividad'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Tipo de actividad
              Text(
                'Tipo de Actividad',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemCount: Activity.types.length,
                itemBuilder: (context, index) {
                  final type = Activity.types[index];
                  final isSelected = _selectedType == type;
                  final color = AppColors.getActivityColor(type);

                  return Card(
                    elevation: isSelected ? 4 : 1,
                    color: isSelected
                        ? color.withOpacity(0.1)
                        : null,
                    child: InkWell(
                      onTap: () => setState(() => _selectedType = type),
                      borderRadius: BorderRadius.circular(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            AppColors.getActivityIcon(type),
                            color: isSelected ? color : Colors.grey,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            type,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected ? color : null,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Horario
              Text(
                'Horario',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: InkWell(
                        onTap: () => _selectTime(context, true),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Inicio',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.access_time, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    timeFormat.format(_startTime),
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      child: InkWell(
                        onTap: () => _selectTime(context, false),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Fin',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.access_time, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    timeFormat.format(_endTime),
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Duración
              TextFormField(
                controller: _durationController,
                decoration: const InputDecoration(
                  labelText: 'Duración (minutos)',
                  prefixIcon: Icon(Icons.timer),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa la duración';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Ingresa un número válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Intensidad
              DropdownButtonFormField<String>(
                value: _selectedIntensity,
                decoration: const InputDecoration(
                  labelText: 'Intensidad',
                  prefixIcon: Icon(Icons.trending_up),
                ),
                items: Activity.intensityLevels.map((intensity) {
                  return DropdownMenuItem(
                    value: intensity,
                    child: Text(intensity),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedIntensity = value);
                  }
                },
              ),
              const SizedBox(height: 16),

              // Distancia (opcional)
              TextFormField(
                controller: _distanceController,
                decoration: const InputDecoration(
                  labelText: 'Distancia (km) - Opcional',
                  prefixIcon: Icon(Icons.straighten),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),

              // Pasos (opcional)
              TextFormField(
                controller: _stepsController,
                decoration: const InputDecoration(
                  labelText: 'Pasos - Opcional',
                  prefixIcon: Icon(Icons.directions_walk),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              // Notas
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notas - Opcional',
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Botón guardar
              CustomButton(
                text: 'Guardar Actividad',
                onPressed: _saveActivity,
                icon: Icons.check,
                isLoading: _isLoading,
                color: AppColors.success,
              ),
            ],
          ),
        ),
      ),
    );
  }
}