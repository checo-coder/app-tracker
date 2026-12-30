import 'package:flutter/material.dart';
import '../../../core/services/api_client.dart';
import '../../../core/services/tracker_service.dart';
import '../../../core/theme/app_theme.dart';
import '../models/persona_model.dart';

class CreatePersonaSheet extends StatefulWidget {
  final TrackerService trackerService;

  const CreatePersonaSheet({super.key, required this.trackerService});

  @override
  State<CreatePersonaSheet> createState() => _CreatePersonaSheetState();
}

class _CreatePersonaSheetState extends State<CreatePersonaSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _dispositivoController = TextEditingController();
  final _emailController = TextEditingController();

  DateTime _fechaNacimiento = DateTime(2015, 1, 1);
  bool _isSaving = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _dispositivoController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFechaNacimiento() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaNacimiento,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _fechaNacimiento = picked);
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final nueva = await widget.trackerService.crearPersona(
        nombre: _nombreController.text,
        fechaNacimiento: _fechaNacimiento,
        email: _emailController.text,
        dispositivoId: _dispositivoController.text,
      );

      if (!mounted) return;
      Navigator.pop<PersonaModel>(context, nueva);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.redAccent),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo vincular la persona.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fechaStr =
        '${_fechaNacimiento.day.toString().padLeft(2, '0')}/'
        '${_fechaNacimiento.month.toString().padLeft(2, '0')}/'
        '${_fechaNacimiento.year}';

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.person_pin_circle_rounded,
                    color: AppColors.accentLilac,
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Vincular Persona y ESP32',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la persona',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => (v == null || v.trim().length < 2)
                    ? 'Ingresa el nombre'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _dispositivoController,
                decoration: const InputDecoration(
                  labelText: 'ID del dispositivo ESP32 (ej. ESP32-GPS-001)',
                  prefixIcon: Icon(Icons.memory_rounded),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Ingresa el DispositivoId del ESP32'
                    : null,
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _seleccionarFechaNacimiento,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha de nacimiento (para calcular edad)',
                    prefixIcon: Icon(Icons.cake_outlined),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        fechaStr,
                        style: const TextStyle(color: Colors.white),
                      ),
                      const Icon(
                        Icons.calendar_month_rounded,
                        color: AppColors.accentLilac,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correo (opcional)',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _guardar,
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Guardar y Monitorear',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
