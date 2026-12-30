import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/models/auth_response.dart';

class PerfilScreen extends StatelessWidget {
  final AuthResponse? usuario;
  final int totalPersonas;
  final VoidCallback onCerrarSesion;

  const PerfilScreen({
    super.key,
    required this.usuario,
    required this.totalPersonas,
    required this.onCerrarSesion,
  });

  static const List<String> _meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  String _formatearFechaCreacion(DateTime? fecha) {
    if (fecha == null) return 'No disponible';
    final d = fecha.day.toString().padLeft(2, '0');
    final mes = _meses[fecha.month - 1];
    return '$d de $mes de ${fecha.year}';
  }

  @override
  Widget build(BuildContext context) {
    final nombre = usuario?.nombre ?? 'Usuario';
    final email = usuario?.email ?? 'Sin correo';
    final inicial = nombre.isNotEmpty ? nombre[0].toUpperCase() : '?';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tarjeta principal del perfil con avatar neón
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.accentLilac.withValues(alpha: 0.45),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryNeon.withValues(alpha: 0.16),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryNeon, AppColors.bgIndigo],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryNeon.withValues(alpha: 0.45),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      inicial,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  nombre,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryNeon.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.accentLilac.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    '$totalPersonas ${totalPersonas == 1 ? "persona vinculada" : "personas vinculadas"}',
                    style: const TextStyle(
                      color: AppColors.accentLilac,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Información de la cuenta
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              'Información de la cuenta',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceDark.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            child: Column(
              children: [
                _PerfilInfoTile(
                  icon: Icons.person_outline_rounded,
                  iconColor: AppColors.accentLilac,
                  etiqueta: 'Nombre completo',
                  valor: nombre,
                ),
                const Divider(color: Colors.white12, height: 1, indent: 60),
                _PerfilInfoTile(
                  icon: Icons.email_outlined,
                  iconColor: const Color(0xFF00E5FF),
                  etiqueta: 'Correo electrónico',
                  valor: email,
                ),
                const Divider(color: Colors.white12, height: 1, indent: 60),
                _PerfilInfoTile(
                  icon: Icons.calendar_today_rounded,
                  iconColor: Colors.greenAccent,
                  etiqueta: 'Fecha de creación',
                  valor: _formatearFechaCreacion(usuario?.fechaCreacion),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Botón de cerrar sesión
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: BorderSide(
                  color: Colors.redAccent.withValues(alpha: 0.7),
                  width: 1.4,
                ),
                backgroundColor: Colors.redAccent.withValues(alpha: 0.08),
              ),
              onPressed: onCerrarSesion,
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'Cerrar sesión',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PerfilInfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String etiqueta;
  final String valor;

  const _PerfilInfoTile({
    required this.icon,
    required this.iconColor,
    required this.etiqueta,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: iconColor.withValues(alpha: 0.16),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        etiqueta,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      subtitle: Text(
        valor,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
