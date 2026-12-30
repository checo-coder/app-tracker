import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Convierte un color hexadecimal del backend (ej. "#FF0000") a [Color]
Color parseHexColor(String hex, {Color fallback = Colors.redAccent}) {
  final cleaned = hex.trim().replaceFirst('#', '');
  if (cleaned.length == 6) {
    final value = int.tryParse('FF$cleaned', radix: 16);
    if (value != null) return Color(value);
  } else if (cleaned.length == 8) {
    final value = int.tryParse(cleaned, radix: 16);
    if (value != null) return Color(value);
  }
  return fallback;
}

/// Marcador estilo radar neón para la ubicación actual del ESP32
class NeonRadarMarker extends StatelessWidget {
  final String? label;

  const NeonRadarMarker({super.key, this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null && label!.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.accentLilac.withValues(alpha: 0.7),
              ),
            ),
            child: Text(
              label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primaryNeon.withValues(alpha: 0.22),
            border: Border.all(
              color: AppColors.accentLilac.withValues(alpha: 0.8),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryNeon.withValues(alpha: 0.55),
                blurRadius: 14,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryNeon,
                border: Border.all(color: Colors.white, width: 2.2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Marcador para el inicio o fin del historial de movimientos
class RouteEndpointMarker extends StatelessWidget {
  final bool isStart;
  final String timeLabel;

  const RouteEndpointMarker({
    super.key,
    required this.isStart,
    required this.timeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor =
        isStart ? const Color(0xFF00E5FF) : AppColors.primaryNeon;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.surfaceDark.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: badgeColor, width: 1.2),
          ),
          child: Text(
            '${isStart ? "Inicio" : "Fin"} $timeLabel',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: badgeColor,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: badgeColor.withValues(alpha: 0.6),
                blurRadius: 8,
              ),
            ],
          ),
          child: Icon(
            isStart ? Icons.play_arrow_rounded : Icons.flag_rounded,
            size: 14,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
