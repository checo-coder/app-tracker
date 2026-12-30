import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/persona_model.dart';

class PersonasScreen extends StatelessWidget {
  final List<PersonaModel> personas;
  final int? personaSeleccionadaId;
  final bool cargando;
  final Future<void> Function() onRefresh;
  final VoidCallback onAgregarPersona;
  final ValueChanged<PersonaModel> onSeleccionarPersona;
  final ValueChanged<PersonaModel> onEliminarPersona;

  const PersonasScreen({
    super.key,
    required this.personas,
    required this.personaSeleccionadaId,
    required this.cargando,
    required this.onRefresh,
    required this.onAgregarPersona,
    required this.onSeleccionarPersona,
    required this.onEliminarPersona,
  });

  Color _colorBateria(int nivel) {
    if (nivel >= 50) return Colors.greenAccent;
    if (nivel >= 20) return Colors.amberAccent;
    return Colors.redAccent;
  }

  IconData _iconoBateria(int nivel) {
    if (nivel >= 85) return Icons.battery_full_rounded;
    if (nivel >= 50) return Icons.battery_5_bar_rounded;
    if (nivel >= 20) return Icons.battery_3_bar_rounded;
    return Icons.battery_alert_rounded;
  }

  String _formatearUltimoReporte(DateTime? fecha) {
    if (fecha == null) return 'Sin señal GPS';
    final d = fecha.day.toString().padLeft(2, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final h = fecha.hour.toString().padLeft(2, '0');
    final min = fecha.minute.toString().padLeft(2, '0');
    return '$d/$m $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentLilac),
      );
    }

    return Column(
      children: [
        // Encabezado con contador y botón para agregar más personas
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Personas (${personas.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Toca una persona para verla en el panel',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: onAgregarPersona,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: const Text(
                  'Agregar',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: RefreshIndicator(
            color: AppColors.primaryNeon,
            onRefresh: onRefresh,
            child: personas.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    children: [
                      const SizedBox(height: 60),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceDark.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.accentLilac.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.groups_2_outlined,
                              size: 60,
                              color: AppColors.accentLilac,
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'No tienes personas registradas',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Agrega a una persona vinculando el ID de su módulo ESP32 para comenzar a monitorearla.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: onAgregarPersona,
                                icon: const Icon(Icons.add_rounded),
                                label: const Text(
                                  'Agregar primera persona',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                    itemCount: personas.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final persona = personas[index];
                      final esActiva = persona.id == personaSeleccionadaId;
                      final tieneUbicacion = persona.ultimaUbicacion != null;

                      return Material(
                        color: AppColors.surfaceDark.withValues(alpha: 0.82),
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: () => onSeleccionarPersona(persona),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: esActiva
                                    ? AppColors.accentLilac
                                    : Colors.white.withValues(alpha: 0.14),
                                width: esActiva ? 1.6 : 1,
                              ),
                              boxShadow: esActiva
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primaryNeon
                                            .withValues(alpha: 0.18),
                                        blurRadius: 14,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.primaryNeon,
                                        AppColors.bgIndigo,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      persona.nombre.isNotEmpty
                                          ? persona.nombre[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              persona.nombre,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          if (esActiva) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primaryNeon
                                                    .withValues(alpha: 0.25),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: AppColors.accentLilac
                                                      .withValues(alpha: 0.7),
                                                ),
                                              ),
                                              child: const Text(
                                                'Activa',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.accentLilac,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.memory_rounded,
                                            size: 13.5,
                                            color: AppColors.accentLilac,
                                          ),
                                          const SizedBox(width: 5),
                                          Flexible(
                                            child: Text(
                                              persona.dispositivoId,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.accentLilac,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 12,
                                        runSpacing: 4,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.cake_outlined,
                                                size: 14,
                                                color: Color(0xFF00E5FF),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${persona.edad} años',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                _iconoBateria(
                                                  persona.bateriaDispositivo,
                                                ),
                                                size: 14,
                                                color: _colorBateria(
                                                  persona.bateriaDispositivo,
                                                ),
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                '${persona.bateriaDispositivo}%',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.circle,
                                                size: 7,
                                                color: tieneUbicacion
                                                    ? Colors.greenAccent
                                                    : Colors.amberAccent,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                _formatearUltimoReporte(
                                                  persona.ultimaUbicacion
                                                      ?.fechaRegistro,
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 11.5,
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Eliminar persona',
                                  onPressed: () => onEliminarPersona(persona),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.redAccent,
                                    size: 22,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
