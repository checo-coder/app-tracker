import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class DashboardHeader extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final bool mostrarAgregar;
  final bool cargando;
  final VoidCallback onAgregarPersona;
  final VoidCallback onRefresh;
  final VoidCallback onLogout;

  const DashboardHeader({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.mostrarAgregar,
    required this.cargando,
    required this.onAgregarPersona,
    required this.onRefresh,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
      child: Row(
        children: [
          const Icon(
            Icons.radar_rounded,
            color: AppColors.accentLilac,
            size: 30,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  subtitulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (mostrarAgregar)
            IconButton(
              tooltip: 'Vincular Persona / ESP32',
              onPressed: onAgregarPersona,
              icon: const Icon(
                Icons.person_add_alt_1_rounded,
                color: AppColors.accentLilac,
              ),
            ),
          IconButton(
            tooltip: 'Actualizar datos',
            onPressed: cargando ? null : onRefresh,
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
