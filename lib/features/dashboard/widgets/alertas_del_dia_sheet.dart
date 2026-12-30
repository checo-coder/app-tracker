import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/alerta_model.dart';

Future<void> mostrarAlertasDelDiaSheet({
  required BuildContext context,
  required List<AlertaModel> alertasHoy,
  required Future<void> Function(int alertaId) onMarcarLeida,
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surfaceDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.amberAccent,
                  size: 26,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Alertas del día (${alertasHoy.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (alertasHoy.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'No se han registrado entradas a zonas prohibidas el día de hoy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: alertasHoy.length,
                  separatorBuilder: (_, _) =>
                      const Divider(color: Colors.white12),
                  itemBuilder: (_, index) {
                    final alerta = alertasHoy[index];
                    final hora =
                        '${alerta.fechaAlerta.hour.toString().padLeft(2, '0')}:'
                        '${alerta.fechaAlerta.minute.toString().padLeft(2, '0')}';

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: alerta.leida
                            ? Colors.white12
                            : Colors.redAccent.withValues(alpha: 0.25),
                        child: Icon(
                          Icons.gpp_maybe_rounded,
                          color: alerta.leida
                              ? Colors.white54
                              : Colors.redAccent,
                        ),
                      ),
                      title: Text(
                        'Zona: ${alerta.geocercaNombre}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Hora: $hora • (${alerta.latitud.toStringAsFixed(4)}, ${alerta.longitud.toStringAsFixed(4)})',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      trailing: alerta.leida
                          ? const Icon(
                              Icons.done_all_rounded,
                              color: Colors.greenAccent,
                              size: 20,
                            )
                          : TextButton(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await onMarcarLeida(alerta.id);
                              },
                              child: const Text('Leída'),
                            ),
                    );
                  },
                ),
              ),
          ],
        ),
      );
    },
  );
}
