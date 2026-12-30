import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class DashboardStatsRow extends StatelessWidget {
  final int edad;
  final int bateria;
  final int alertasHoy;
  final VoidCallback onTapAlertas;

  const DashboardStatsRow({
    super.key,
    required this.edad,
    required this.bateria,
    required this.alertasHoy,
    required this.onTapAlertas,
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

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.cake_rounded,
            iconColor: const Color(0xFF00E5FF),
            titulo: 'Edad',
            valor: '$edad años',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: _iconoBateria(bateria),
            iconColor: _colorBateria(bateria),
            titulo: 'Batería',
            valor: '$bateria%',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: alertasHoy > 0
                ? Icons.notifications_active_rounded
                : Icons.shield_outlined,
            iconColor: alertasHoy > 0 ? Colors.redAccent : Colors.greenAccent,
            titulo: 'Alertas hoy',
            valor: '$alertasHoy',
            resaltarAlerta: alertasHoy > 0,
            onTap: onTapAlertas,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String titulo;
  final String valor;
  final bool resaltarAlerta;
  final VoidCallback? onTap;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.titulo,
    required this.valor,
    this.resaltarAlerta = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: resaltarAlerta
          ? Colors.redAccent.withValues(alpha: 0.16)
          : AppColors.surfaceDark.withValues(alpha: 0.78),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: resaltarAlerta
                  ? Colors.redAccent.withValues(alpha: 0.75)
                  : Colors.white.withValues(alpha: 0.14),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: 26),
              const SizedBox(height: 8),
              Text(
                valor,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
